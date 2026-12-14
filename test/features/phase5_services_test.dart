// Service-layer tests for Phase 5: cash register, expenses (+ their cash
// impact), client balances/payments, and the dashboard's turnover/profit
// formulas.

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/achats/achats_service.dart';
import 'package:etahadi/features/caisse/caisse_service.dart';
import 'package:etahadi/features/clients/clients_service.dart';
import 'package:etahadi/features/dashboard/dashboard_service.dart';
import 'package:etahadi/features/depenses/depenses_service.dart';
import 'package:etahadi/features/ventes/ventes_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  group('CaisseService', () {
    test('balance sums IN and subtracts OUT', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = CaisseService(db);

      await service.createManualMovement(actingUser: gerant, type: 'IN', montant: 500000, libelle: 'Apport');
      await service.createManualMovement(actingUser: gerant, type: 'OUT', montant: 120000, libelle: 'Retrait');

      final balance = await service.watchBalance().first;
      expect(balance, 380000);
    });

    test('CAISSIER cannot record a manual movement', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      expect(
        () => CaisseService(db).createManualMovement(actingUser: caissier, type: 'IN', montant: 1000, libelle: 'x'),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects a non-positive amount', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      expect(
        () => CaisseService(db).createManualMovement(actingUser: gerant, type: 'IN', montant: 0, libelle: 'x'),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('DepensesService', () {
    test('an Espèces expense posts a matching cash-out movement', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final categoryId = await _seedCategory(db);
      final service = DepensesService(db);

      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 1),
        montant: 50000,
        paymentMode: 'Espèces',
        libelle: 'Carburant camion',
      );

      final cash = await db.select(db.cashMovements).get();
      expect(cash, hasLength(1));
      expect(cash.single.type, 'OUT');
      expect(cash.single.montant, 50000);
    });

    test('a Chèque expense does not touch the cash register', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final categoryId = await _seedCategory(db);
      final service = DepensesService(db);

      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 1),
        montant: 50000,
        paymentMode: 'Chèque',
      );

      expect(await db.select(db.cashMovements).get(), isEmpty);
    });

    test('deleting an expense removes its cash movement too', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final categoryId = await _seedCategory(db);
      final service = DepensesService(db);

      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 1),
        montant: 50000,
        paymentMode: 'Espèces',
      );
      final expenseId = (await db.select(db.expenses).get()).single.id;

      await service.delete(actingUser: caissier, id: expenseId);

      expect(await db.select(db.expenses).get(), isEmpty);
      expect(await db.select(db.cashMovements).get(), isEmpty);
    });

    test('CAISSIER cannot create a category, but can create an expense', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final service = DepensesService(db);

      expect(
        () => service.createCategory(actingUser: caissier, nom: 'Test'),
        throwsA(isA<StateError>()),
      );

      final categoryId = await _seedCategory(db);
      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime.now(),
        montant: 1000,
        paymentMode: 'Espèces',
      );
      expect(await db.select(db.expenses).get(), hasLength(1));
    });
  });

  group('ClientsService balances/payments', () {
    test('balance reflects a Crédit sale debit, then a payment credits it back', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db);
      final clientId = await _seedClient(db);

      final venteId = await VentesService(db).createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 4, 1),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await VentesService(db).validate(actingUser: caissier, documentId: venteId);

      final clientsService = ClientsService(db);
      var balances = await clientsService.watchBalances().first;
      var balance = balances.firstWhere((b) => b.client.id == clientId).balance;
      expect(balance, greaterThan(0));
      final owed = balance;

      await clientsService.recordPayment(
        actingUser: gerant,
        clientId: clientId,
        montant: owed,
        paymentMode: 'Espèces',
      );

      balances = await clientsService.watchBalances().first;
      balance = balances.firstWhere((b) => b.client.id == clientId).balance;
      expect(balance, 0);

      final cash = await db.select(db.cashMovements).get();
      expect(cash, hasLength(1));
      expect(cash.single.type, 'IN');
      expect(cash.single.montant, owed);
    });

    test('CAISSIER cannot record a client payment', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final clientId = await _seedClient(db);
      expect(
        () => ClientsService(db).recordPayment(
          actingUser: caissier,
          clientId: clientId,
          montant: 1000,
          paymentMode: 'Espèces',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('DashboardService', () {
    test('computeFinance combines feed sales, COGS, milk margin and expenses', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, prixAchat: 280000, prixVente: 320000);
      final clientId = await _seedClient(db);
      final fournisseurId = await _seedFournisseur(db);
      final eleveurId = await _seedEleveur(db);
      final laiterieId = await _seedLaiterie(db);
      final categoryId = await _seedCategory(db);

      // Feed sale: 10 units at 320000, cost 280000 each -> COGS line = 2 800 000.
      final venteId = await VentesService(db).createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 4, 5),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0),
        ],
      );
      await VentesService(db).validate(actingUser: caissier, documentId: venteId);

      // Unrelated purchase: should NOT affect turnover/COGS.
      final achatId = await AchatsService(db).createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 4, 2),
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 50, prixUnitaire: 280000, tvaRate: 0),
        ],
      );
      await AchatsService(db).validate(actingUser: gerant, documentId: achatId);

      // Milk: delivered 100L at 6000 (revenue 600 000), collected 100L at 4500 (cost 450 000) -> margin 150 000.
      await db.into(db.milkDeliveries).insert(
            MilkDeliveriesCompanion.insert(laiterieId: laiterieId, date: DateTime(2026, 4, 10), litres: 100, prixUnitaire: 6000),
          );
      await db.into(db.milkCollections).insert(
            MilkCollectionsCompanion.insert(
              eleveurId: eleveurId,
              date: DateTime(2026, 4, 10),
              litresMatin: const Value(100),
              prixUnitaire: 4500,
            ),
          );

      // Expense: 80 000.
      await DepensesService(db).create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 15),
        montant: 80000,
        paymentMode: 'Espèces',
      );

      final finance = await DashboardService(db).computeFinance(
        start: DateTime(2026, 4, 1),
        end: DateTime(2026, 4, 30),
      );

      expect(finance.feedSalesHt, 3200000); // 10 * 320000, no TVA
      expect(finance.cogs, 2800000); // 10 * 280000
      expect(finance.milkMargin, 150000); // 600000 - 450000
      expect(finance.turnover, 3200000 + 150000);
      expect(finance.grossProfit, 3200000 - 2800000);
      expect(finance.totalExpenses, 80000);
      expect(finance.netProfit, finance.grossProfit - 80000);
    });

    test('an AVOIR in the period subtracts back out of turnover and COGS', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, prixAchat: 280000, prixVente: 320000);
      final clientId = await _seedClient(db);

      final venteId = await VentesService(db).createDraft(
        actingUser: gerant,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 4, 5),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0),
        ],
      );
      await VentesService(db).validate(actingUser: gerant, documentId: venteId);
      // createAvoir stamps today's real date (a credit note issued later
      // belongs to that later period) — query a wide window so both the
      // original sale and the avoir fall inside it, regardless of when
      // this test actually runs.
      await VentesService(db).createAvoir(actingUser: gerant, factureId: venteId);

      final finance = await DashboardService(db).computeFinance(
        start: DateTime(2020, 1, 1),
        end: DateTime(2030, 12, 31),
      );
      expect(finance.feedSalesHt, 0);
      expect(finance.cogs, 0);
    });

    test('computeCashBalanceNow and computeTotalCreances reflect current state', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final clientId = await _seedClient(db);

      await CaisseService(db).createManualMovement(actingUser: gerant, type: 'IN', montant: 200000, libelle: 'Apport');
      await ClientsService(db).recordPayment(actingUser: gerant, clientId: clientId, montant: 1000, paymentMode: 'Chèque');
      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'CLIENT',
              tiersId: clientId,
              date: DateTime.now(),
              debit: const Value(50000),
            ),
          );

      final service = DashboardService(db);
      expect(await service.computeCashBalanceNow(), 200000);
      // Debit 50000 minus the 1000 credit payment just recorded.
      expect(await service.computeTotalCreances(), 49000);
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

Future<int> _seedCategory(AppDatabase db) {
  return db.into(db.expenseCategories).insert(
        ExpenseCategoriesCompanion.insert(nom: 'Cat-${DateTime.now().microsecondsSinceEpoch}'),
      );
}

Future<int> _seedProduit(AppDatabase db, {int prixAchat = 280000, int prixVente = 320000}) {
  return db.into(db.produits).insert(
        ProduitsCompanion.insert(
          code: 'PRD-${DateTime.now().microsecondsSinceEpoch}',
          designation: 'Son de blé',
          unite: 'Sac 50kg',
          prixAchat: prixAchat,
          prixVente: prixVente,
          tvaRate: 0.19,
          // Generous default so these tests (which validate real sales)
          // aren't tripped up by the insufficient-stock guard.
          stockInitial: const Value(1000),
        ),
      );
}

Future<int> _seedClient(AppDatabase db) {
  return db.into(db.clients).insert(
        ClientsCompanion.insert(code: 'CLI-${DateTime.now().microsecondsSinceEpoch}', nom: 'Client Test'),
      );
}

Future<int> _seedFournisseur(AppDatabase db) {
  return db.into(db.fournisseurs).insert(FournisseursCompanion.insert(nom: 'Fournisseur Test'));
}

Future<int> _seedEleveur(AppDatabase db) {
  return db.into(db.eleveurs).insert(
        EleveursCompanion.insert(code: 'ELV-${DateTime.now().microsecondsSinceEpoch}', nom: 'Éleveur Test'),
      );
}

Future<int> _seedLaiterie(AppDatabase db) {
  return db.into(db.laiteries).insert(LaiteriesCompanion.insert(nom: 'Laiterie Test'));
}
