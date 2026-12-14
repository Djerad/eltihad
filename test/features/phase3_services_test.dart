// Service-layer tests for Phase 3: sales (Facture/BL), payment-mode side
// effects (Crédit ledger debit, Espèces cash-in), sequential numbering,
// stock decrement on validation, and full cancellation via Avoir.

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/stock/stock_service.dart';
import 'package:etahadi/features/ventes/ventes_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.into(db.taxBrackets).insert(
          TaxBracketsCompanion.insert(type: 'TIMBRE', minAmount: 0, maxAmount: const Value(null), rate: 0.01),
        );
  });

  tearDown(() => db.close());

  group('VentesService drafts', () {
    test('a draft has no numero and does not move stock until validated', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 100, stockMin: 0);
      final clientId = await _seedClient(db);

      final documentId = await VentesService(db).createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );

      final doc = await (db.select(db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      expect(doc.numero, isNull);
      expect(doc.statut, 'DRAFT');
      expect(doc.totalHt, 3200000);
      expect(doc.totalTva, 608000);
      // 1% timbre on (HT+TVA) = 3 808 000 -> 38 080, since paid in Espèces.
      expect(doc.timbre, 38080);
      expect(doc.totalTtc, 3846080);

      final states = await StockService(db).watchStockState().first;
      expect(states.firstWhere((s) => s.produit.id == produitId).current, 100);
    });

    test('timbre is zero for a non-cash payment mode', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final clientId = await _seedClient(db);

      final documentId = await VentesService(db).createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      final doc = await (db.select(db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      expect(doc.timbre, 0);
      expect(doc.totalTtc, doc.totalHt + doc.totalTva);
    });
  });

  group('VentesService validate', () {
    test('assigns a sequential number per type/year and decrements stock', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 100, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final factureId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Chèque',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      final blId = await service.createDraft(
        actingUser: caissier,
        type: 'BL',
        clientId: clientId,
        date: DateTime(2026, 3, 2),
        paymentMode: 'Chèque',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 5, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );

      await service.validate(actingUser: caissier, documentId: factureId);
      await service.validate(actingUser: caissier, documentId: blId);

      final facture = await (db.select(db.documents)..where((d) => d.id.equals(factureId))).getSingle();
      final bl = await (db.select(db.documents)..where((d) => d.id.equals(blId))).getSingle();
      // Independent numbering sequences per type: both start at 1.
      expect(facture.numero, 1);
      expect(bl.numero, 1);
      expect(facture.statut, 'VALIDATED');

      final states = await StockService(db).watchStockState().first;
      expect(states.firstWhere((s) => s.produit.id == produitId).current, 85);
    });

    test('Crédit payment creates a debit in the client ledger', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 100, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final documentId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: caissier, documentId: documentId);

      final movements = await (db.select(db.tiersMovements)..where((t) => t.tiersId.equals(clientId))).get();
      expect(movements, hasLength(1));
      expect(movements.single.debit, 3808000);
      expect(await (db.select(db.cashMovements)).get(), isEmpty);
    });

    test('Espèces payment records a cash-in movement, no ledger entry', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 100, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final documentId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: caissier, documentId: documentId);

      final cash = await (db.select(db.cashMovements)).get();
      expect(cash, hasLength(1));
      expect(cash.single.type, 'IN');
      expect(await (db.select(db.tiersMovements)).get(), isEmpty);
    });

    test('CAISSIER can create and validate a sale (data entry role)', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final documentId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime.now(),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: caissier, documentId: documentId);
      final doc = await (db.select(db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      expect(doc.statut, 'VALIDATED');
    });

    test('rejects validation when the line quantity exceeds real current stock', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 5, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final documentId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );

      expect(
        () => service.validate(actingUser: caissier, documentId: documentId),
        throwsA(isA<StateError>().having((e) => e.message, 'message', contains('Stock insuffisant'))),
      );

      // Nothing must have changed: no numbering, no stock movement, no
      // stale VALIDATED status — the whole attempt rolled back.
      final doc = await (db.select(db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      expect(doc.statut, 'DRAFT');
      expect(doc.numero, isNull);
      final states = await StockService(db).watchStockState().first;
      expect(states.firstWhere((s) => s.produit.id == produitId).current, 5);
    });

    test('sums quantities across lines of the same product before checking stock', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final documentId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 6, prixUnitaire: 320000, tvaRate: 0.19),
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 6, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );

      // 6 + 6 = 12 > 10 available, even though no single line exceeds it.
      expect(
        () => service.validate(actingUser: caissier, documentId: documentId),
        throwsA(isA<StateError>()),
      );
    });

    test('allows validation when the quantity exactly matches current stock', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final documentId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );

      await service.validate(actingUser: caissier, documentId: documentId);
      final doc = await (db.select(db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      expect(doc.statut, 'VALIDATED');
    });
  });

  group('VentesService createAvoir', () {
    test('CAISSIER cannot create an avoir', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final factureId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime.now(),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: caissier, documentId: factureId);

      expect(
        () => service.createAvoir(actingUser: caissier, factureId: factureId),
        throwsA(isA<StateError>()),
      );
    });

    test('cancels the facture: restocks, reverses the Crédit debt, and cannot be done twice', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 100, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final factureId = await service.createDraft(
        actingUser: gerant,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: gerant, documentId: factureId);

      final avoirId = await service.createAvoir(actingUser: gerant, factureId: factureId);
      final avoir = await (db.select(db.documents)..where((d) => d.id.equals(avoirId))).getSingle();
      expect(avoir.type, 'AVOIR');
      expect(avoir.avoirOfId, factureId);
      expect(avoir.numero, 1);

      final states = await StockService(db).watchStockState().first;
      expect(states.firstWhere((s) => s.produit.id == produitId).current, 100);

      final movements = await (db.select(db.tiersMovements)..where((t) => t.tiersId.equals(clientId))).get();
      final totalDebit = movements.fold<int>(0, (sum, m) => sum + m.debit);
      final totalCredit = movements.fold<int>(0, (sum, m) => sum + m.credit);
      expect(totalDebit, totalCredit);

      final original = await (db.select(db.documents)..where((d) => d.id.equals(factureId))).getSingle();
      expect(original.statut, 'VALIDATED'); // never edited

      expect(
        () => service.createAvoir(actingUser: gerant, factureId: factureId),
        throwsA(isA<StateError>()),
      );
    });

    test('only a validated FACTURE can be cancelled, not a BL or a draft', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final blId = await service.createDraft(
        actingUser: gerant,
        type: 'BL',
        clientId: clientId,
        date: DateTime.now(),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: gerant, documentId: blId);
      expect(() => service.createAvoir(actingUser: gerant, factureId: blId), throwsA(isA<StateError>()));

      final draftFactureId = await service.createDraft(
        actingUser: gerant,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime.now(),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      expect(
        () => service.createAvoir(actingUser: gerant, factureId: draftFactureId),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('VentesService draft lifecycle', () {
    test('a validated document can no longer be edited or deleted', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 0);
      final clientId = await _seedClient(db);
      final service = VentesService(db);

      final documentId = await service.createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime.now(),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 320000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: caissier, documentId: documentId);

      expect(
        () => service.updateDraft(
          actingUser: caissier,
          documentId: documentId,
          clientId: clientId,
          date: DateTime.now(),
          paymentMode: 'Crédit',
          lines: [
            VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 2, prixUnitaire: 1, tvaRate: 0),
          ],
        ),
        throwsA(isA<StateError>()),
      );
      expect(() => service.deleteDraft(actingUser: caissier, documentId: documentId), throwsA(isA<StateError>()));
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

Future<int> _seedProduit(AppDatabase db, {required double stockInitial, required double stockMin}) {
  return db.into(db.produits).insert(
        ProduitsCompanion.insert(
          code: 'PRD-${DateTime.now().microsecondsSinceEpoch}',
          designation: 'Son de blé',
          unite: 'Sac 50kg',
          prixAchat: 280000,
          prixVente: 320000,
          tvaRate: 0.19,
          stockInitial: Value(stockInitial),
          stockMin: Value(stockMin),
        ),
      );
}

Future<int> _seedClient(AppDatabase db) {
  return db.into(db.clients).insert(
        ClientsCompanion.insert(code: 'CLI-${DateTime.now().microsecondsSinceEpoch}', nom: 'Client Test'),
      );
}
