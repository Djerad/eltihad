// Service-layer tests for Phase 6: reports by period (ventes, achats,
// lait, stock, depenses, creances) and global search.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/achats/achats_service.dart';
import 'package:etahadi/features/depenses/depenses_service.dart';
import 'package:etahadi/features/lait/lait_service.dart';
import 'package:etahadi/features/rapports/rapports_service.dart';
import 'package:etahadi/features/ventes/ventes_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  late AppDatabase db;
  late RapportsService rapports;

  setUpAll(() => initializeDateFormatting('fr_FR'));

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    rapports = RapportsService(db, VentesService(db), AchatsService(db), LaitService(db), DepensesService(db));
  });

  tearDown(() => db.close());

  group('ventes report', () {
    test('includes validated sales in the period and excludes drafts', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db);
      final clientId = await _seedClient(db, nom: 'Ferme El Baraka');
      final ventes = VentesService(db);

      final validatedId = await ventes.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 5, 10),
        paymentMode: 'Espèces',
        lines: [VenteLineInput(produitId: produitId, designation: 'Son', quantite: 10, prixUnitaire: 3200, tvaRate: 0)],
      );
      await ventes.validate(actingUser: caissier, documentId: validatedId);

      await ventes.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 5, 11),
        paymentMode: 'Espèces',
        lines: [VenteLineInput(produitId: produitId, designation: 'Son', quantite: 1, prixUnitaire: 3200, tvaRate: 0)],
      );

      final result = await rapports.report(ReportType.ventes, start: DateTime(2026, 5, 1), end: DateTime(2026, 5, 31));
      expect(result.rows, hasLength(1));
      expect(result.rows.single[3], 'Ferme El Baraka');
      expect(result.totalsRow, isNotNull);
    });

    test('an AVOIR subtracts from the total', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db);
      final clientId = await _seedClient(db);
      final ventes = VentesService(db);

      final factureId = await ventes.createDraft(
        actingUser: gerant,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 5, 10),
        paymentMode: 'Crédit',
        lines: [VenteLineInput(produitId: produitId, designation: 'Son', quantite: 10, prixUnitaire: 3200, tvaRate: 0)],
      );
      await ventes.validate(actingUser: gerant, documentId: factureId);
      await ventes.createAvoir(actingUser: gerant, factureId: factureId);

      // Wide window: the avoir is stamped with today's real date.
      final result = await rapports.report(ReportType.ventes, start: DateTime(2020, 1, 1), end: DateTime(2030, 12, 31));
      expect(result.rows, hasLength(2));
      // Facture (+32 000) and Avoir (-32 000) net to zero.
      expect(result.totalsRow![4], 'TOTAL');
      expect(result.totalsRow![5], startsWith('0'));
    });
  });

  group('achats report', () {
    test('includes a validated bon d\'entrée', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db);
      final fournisseurId = await _seedFournisseur(db, nom: 'Minoterie Test');
      final achats = AchatsService(db);

      final docId = await achats.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 5, 5),
        paymentMode: 'Crédit',
        lines: [AchatLineInput(produitId: produitId, designation: 'Son', quantite: 50, prixUnitaire: 2800, tvaRate: 0)],
      );
      await achats.validate(actingUser: gerant, documentId: docId);

      final result = await rapports.report(ReportType.achats, start: DateTime(2026, 5, 1), end: DateTime(2026, 5, 31));
      expect(result.rows, hasLength(1));
      expect(result.rows.single[2], 'Minoterie Test');
    });
  });

  group('lait report', () {
    test('includes a statement whose period ends inside the window', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final eleveurId = await _seedEleveur(db, nom: 'Bentaleb');
      final lait = LaitService(db);

      await lait.saveDailyEntries(date: DateTime(2026, 5, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 50, prixUnitaire: 45),
      ]);
      final statementId = await lait.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 5, 1),
        periodEnd: DateTime(2026, 5, 31),
      );
      await lait.validateStatement(actingUser: gerant, statementId: statementId);

      final result = await rapports.report(ReportType.lait, start: DateTime(2026, 5, 1), end: DateTime(2026, 5, 31));
      expect(result.rows, hasLength(1));
      expect(result.rows.single[0], 'Bentaleb');
    });
  });

  group('stock report', () {
    test('lists movements in the period with a signed quantity', () async {
      final produitId = await _seedProduit(db);
      await db.into(db.stockMovements).insert(
            StockMovementsCompanion.insert(produitId: produitId, type: 'IN', quantite: 20, date: DateTime(2026, 5, 3)),
          );
      await db.into(db.stockMovements).insert(
            StockMovementsCompanion.insert(produitId: produitId, type: 'OUT', quantite: 5, date: DateTime(2026, 5, 4)),
          );

      final result = await rapports.report(ReportType.stock, start: DateTime(2026, 5, 1), end: DateTime(2026, 5, 31));
      expect(result.rows, hasLength(2));
      expect(result.rows[0][3], startsWith('+'));
      expect(result.rows[1][3], startsWith('-'));
    });
  });

  group('depenses report', () {
    test('sums expenses in the period', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final categoryId = await db.into(db.expenseCategories).insert(ExpenseCategoriesCompanion.insert(nom: 'Carburant'));
      final depenses = DepensesService(db);

      await depenses.create(actingUser: caissier, categoryId: categoryId, date: DateTime(2026, 5, 2), montant: 300, paymentMode: 'Espèces');
      await depenses.create(actingUser: caissier, categoryId: categoryId, date: DateTime(2026, 5, 20), montant: 200, paymentMode: 'Chèque');

      final result = await rapports.report(ReportType.depenses, start: DateTime(2026, 5, 1), end: DateTime(2026, 5, 31));
      expect(result.rows, hasLength(2));
      expect(result.totalsRow![2], startsWith('500'));
    });
  });

  group('creances report', () {
    test('only lists clients with a positive balance as of the given date', () async {
      final debtorId = await _seedClient(db, nom: 'Débiteur');
      final evenId = await _seedClient(db, nom: 'À jour');

      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(tiersType: 'CLIENT', tiersId: debtorId, date: DateTime(2026, 5, 1), debit: const Value(800)),
          );
      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(tiersType: 'CLIENT', tiersId: evenId, date: DateTime(2026, 5, 1), debit: const Value(500)),
          );
      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(tiersType: 'CLIENT', tiersId: evenId, date: DateTime(2026, 5, 2), credit: const Value(500)),
          );

      final result = await rapports.report(ReportType.creances, start: DateTime(2026, 5, 1), end: DateTime(2026, 5, 31));
      expect(result.rows, hasLength(1));
      expect(result.rows.single[1], 'Débiteur');
    });
  });

  group('search', () {
    test('finds matches across ventes, achats, lait and depenses by name/label', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db);
      final clientId = await _seedClient(db, nom: 'Boucherie Ennour');
      final fournisseurId = await _seedFournisseur(db, nom: 'Agro-Semences Est');
      final eleveurId = await _seedEleveur(db, nom: 'Cherif');
      final categoryId = await db.into(db.expenseCategories).insert(ExpenseCategoriesCompanion.insert(nom: 'Loyer'));

      final venteId = await VentesService(db).createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 5, 1),
        paymentMode: 'Espèces',
        lines: [VenteLineInput(produitId: produitId, designation: 'Son', quantite: 1, prixUnitaire: 3200, tvaRate: 0)],
      );
      await VentesService(db).validate(actingUser: caissier, documentId: venteId);

      final achatId = await AchatsService(db).createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 5, 2),
        paymentMode: 'Crédit',
        lines: [AchatLineInput(produitId: produitId, designation: 'Son', quantite: 1, prixUnitaire: 2800, tvaRate: 0)],
      );
      await AchatsService(db).validate(actingUser: gerant, documentId: achatId);

      await LaitService(db).saveDailyEntries(date: DateTime(2026, 5, 3), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 20, prixUnitaire: 45),
      ]);
      final statementId = await LaitService(db).generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 5, 1),
        periodEnd: DateTime(2026, 5, 31),
      );
      await LaitService(db).validateStatement(actingUser: gerant, statementId: statementId);

      await DepensesService(db).create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 5, 4),
        montant: 600,
        paymentMode: 'Virement',
        libelle: 'Loyer mai',
      );

      expect((await rapports.search('boucherie ennour')).map((r) => r.type), contains('Facture'));
      expect((await rapports.search('AGRO-SEMENCES')).map((r) => r.type), contains("Bon d'entrée"));
      expect((await rapports.search('cherif')).map((r) => r.type), contains('Relevé lait'));
      expect((await rapports.search('loyer')).map((r) => r.type), contains('Dépense'));
      expect(await rapports.search(''), isEmpty);
      expect(await rapports.search('zzz-no-match'), isEmpty);
    });
  });
}

Future<User> _seedUser(AppDatabase db, {required String role}) async {
  final id = await db.into(db.users).insert(
        UsersCompanion.insert(
          username: 'seed_${role.toLowerCase()}_${DateTime.now().microsecondsSinceEpoch}',
          passwordHash: 'unused',
          fullName: 'Seed $role',
          role: role,
        ),
      );
  return (db.select(db.users)..where((u) => u.id.equals(id))).getSingle();
}

Future<int> _seedProduit(AppDatabase db) {
  return db.into(db.produits).insert(
        ProduitsCompanion.insert(
          code: 'PRD-${DateTime.now().microsecondsSinceEpoch}',
          designation: 'Son de blé',
          unite: 'Sac 50kg',
          prixAchat: 2800,
          prixVente: 3200,
          tvaRate: 0.19,
          // Generous default so these tests (which validate real sales)
          // aren't tripped up by the insufficient-stock guard.
          stockInitial: const Value(1000),
        ),
      );
}

Future<int> _seedClient(AppDatabase db, {String nom = 'Client Test'}) {
  return db.into(db.clients).insert(
        ClientsCompanion.insert(code: 'CLI-${DateTime.now().microsecondsSinceEpoch}', nom: nom),
      );
}

Future<int> _seedFournisseur(AppDatabase db, {String nom = 'Fournisseur Test'}) {
  return db.into(db.fournisseurs).insert(FournisseursCompanion.insert(nom: nom));
}

Future<int> _seedEleveur(AppDatabase db, {String nom = 'Éleveur Test'}) {
  return db.into(db.eleveurs).insert(
        EleveursCompanion.insert(code: 'ELV-${DateTime.now().microsecondsSinceEpoch}', nom: nom),
      );
}
