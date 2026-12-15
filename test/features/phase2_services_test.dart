// Service-layer tests for Phase 2: products, stock state/adjustments, and
// purchase entries (Bon d'entrée) including sequential numbering and the
// resulting stock movements.

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/achats/achats_service.dart';
import 'package:etahadi/features/fournisseurs/fournisseurs_service.dart';
import 'package:etahadi/features/produits/produits_service.dart';
import 'package:etahadi/features/stock/stock_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  group('ProduitsService', () {
    test('CAISSIER cannot create a product', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      expect(
        () => ProduitsService(db).create(
          actingUser: caissier,
          code: 'PRD-100',
          designation: 'Test',
          unite: 'Kg',
          prixAchat: 10,
          prixVente: 12,
          tvaRate: 0.19,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('a duplicate code is rejected with a friendly message', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = ProduitsService(db);
      await service.create(
        actingUser: gerant,
        code: 'PRD-100',
        designation: 'Premier',
        unite: 'Kg',
        prixAchat: 10,
        prixVente: 12,
        tvaRate: 0.19,
      );
      expect(
        () => service.create(
          actingUser: gerant,
          code: 'PRD-100',
          designation: 'Doublon',
          unite: 'Kg',
          prixAchat: 10,
          prixVente: 12,
          tvaRate: 0.19,
        ),
        throwsA(isA<StateError>().having((e) => e.message, 'message', contains('existe déjà'))),
      );
    });
  });

  group('StockService', () {
    test('current stock reflects stock_initial plus adjustments', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 50, stockMin: 10);

      await StockService(db).createAdjustment(
        actingUser: gerant,
        produitId: produitId,
        quantite: -5,
        note: 'Casse',
      );

      final states = await StockService(db).watchStockState().first;
      final state = states.firstWhere((s) => s.produit.id == produitId);
      expect(state.current, 45);
      expect(state.isBelowMin, isFalse);
    });

    test('CAISSIER cannot record an adjustment', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 1);
      expect(
        () => StockService(db)
            .createAdjustment(actingUser: caissier, produitId: produitId, quantite: 1, note: ''),
        throwsA(isA<StateError>()),
      );
    });

    test('a zero-quantity adjustment is rejected', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 10, stockMin: 1);
      expect(
        () => StockService(db)
            .createAdjustment(actingUser: gerant, produitId: produitId, quantite: 0, note: ''),
        throwsA(isA<StateError>()),
      );
    });

    test('watchStockState emits a new value when a movement is inserted while already subscribed '
        '(regression: used to only react to the produits table, not stock_movements)', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 50, stockMin: 10);
      final service = StockService(db);

      final emissions = <double>[];
      final subscription = service.watchStockState().listen((states) {
        emissions.add(states.firstWhere((s) => s.produit.id == produitId).current);
      });
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      expect(emissions, [50]);

      await service.createAdjustment(actingUser: gerant, produitId: produitId, quantite: -5, note: 'Casse');
      await pumpEventQueue();

      expect(emissions, [50, 45]);
    });
  });

  group('AchatsService', () {
    test('a draft has no numero and does not move stock until validated', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);

      final documentId = await AchatsService(db).createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 1, 15),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(
            produitId: produitId,
            designation: 'Son de blé',
            quantite: 10,
            prixUnitaire: 2800,
            tvaRate: 0.19,
          ),
        ],
      );

      final doc = await (db.select(db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      expect(doc.numero, isNull);
      expect(doc.statut, 'DRAFT');
      expect(doc.totalHt, 28000);
      expect(doc.totalTva, 5320);
      expect(doc.totalTtc, 33320);

      final states = await StockService(db).watchStockState().first;
      expect(states.firstWhere((s) => s.produit.id == produitId).current, 0);
    });

    test('validating assigns a sequential number and creates an IN movement', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final firstId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 1, 10),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0.19),
        ],
      );
      final secondId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 2, 1),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 5, prixUnitaire: 2800, tvaRate: 0.19),
        ],
      );

      await service.validate(actingUser: gerant, documentId: firstId);
      await service.validate(actingUser: gerant, documentId: secondId);

      final first = await (db.select(db.documents)..where((d) => d.id.equals(firstId))).getSingle();
      final second = await (db.select(db.documents)..where((d) => d.id.equals(secondId))).getSingle();
      expect(first.numero, 1);
      expect(second.numero, 2);
      expect(first.statut, 'VALIDATED');

      final states = await StockService(db).watchStockState().first;
      expect(states.firstWhere((s) => s.produit.id == produitId).current, 15);
    });

    test('a validated document can no longer be edited, deleted or re-validated', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final documentId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 1, 10),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);

      expect(
        () => service.updateDraft(
          actingUser: gerant,
          documentId: documentId,
          fournisseurId: fournisseurId,
          date: DateTime(2026, 1, 11),
          paymentMode: 'Crédit',
          lines: [
            AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 1, tvaRate: 0),
          ],
        ),
        throwsA(isA<StateError>()),
      );
      expect(() => service.deleteDraft(actingUser: gerant, documentId: documentId), throwsA(isA<StateError>()));
      expect(() => service.validate(actingUser: gerant, documentId: documentId), throwsA(isA<StateError>()));
    });

    test('CAISSIER cannot create a purchase entry', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);

      expect(
        () => AchatsService(db).createDraft(
          actingUser: caissier,
          fournisseurId: fournisseurId,
          date: DateTime.now(),
          paymentMode: 'Crédit',
          lines: [
            AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 1, tvaRate: 0),
          ],
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('validating a credit purchase posts a debit to the supplier ledger', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final documentId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 3, 1),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);

      final balances = await FournisseursService(db).watchBalances().first;
      final balance = balances.firstWhere((b) => b.fournisseur.id == fournisseurId);
      expect(balance.balance, 28000);
    });

    test('validating a cash purchase posts no debt, only a cash OUT movement', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final documentId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 3, 2),
        paymentMode: 'Espèces',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);

      final balances = await FournisseursService(db).watchBalances().first;
      final balance = balances.firstWhere((b) => b.fournisseur.id == fournisseurId);
      expect(balance.balance, 0);

      final cashOut = await (db.select(db.cashMovements)..where((m) => m.sourceType.equals('ACHAT'))).get();
      expect(cashOut, hasLength(1));
      expect(cashOut.single.type, 'OUT');
      expect(cashOut.single.montant, 28000);
    });

    test('recording a cash payment to a supplier reduces the balance and posts a cash OUT', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final achats = AchatsService(db);
      final fournisseurs = FournisseursService(db);

      final documentId = await achats.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 3, 3),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await achats.validate(actingUser: gerant, documentId: documentId);

      await fournisseurs.recordPayment(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        montant: 10000,
        paymentMode: 'Espèces',
      );

      final balances = await fournisseurs.watchBalances().first;
      final balance = balances.firstWhere((b) => b.fournisseur.id == fournisseurId);
      expect(balance.balance, 28000 - 10000);

      final cashOut =
          await (db.select(db.cashMovements)..where((m) => m.sourceType.equals('PAIEMENT_FOURNISSEUR'))).get();
      expect(cashOut, hasLength(1));
      expect(cashOut.single.type, 'OUT');
      expect(cashOut.single.montant, 10000);
    });

    test('a payment to a supplier cannot exceed the current balance (would go negative)', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final achats = AchatsService(db);
      final fournisseurs = FournisseursService(db);

      final documentId = await achats.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 3, 4),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await achats.validate(actingUser: gerant, documentId: documentId);

      expect(
        () => fournisseurs.recordPayment(
          actingUser: gerant,
          fournisseurId: fournisseurId,
          montant: 28001,
          paymentMode: 'Espèces',
        ),
        throwsA(isA<StateError>()),
      );

      // Exactly the balance is still allowed.
      await fournisseurs.recordPayment(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        montant: 28000,
        paymentMode: 'Espèces',
      );
      final balance =
          (await fournisseurs.watchBalances().first).firstWhere((b) => b.fournisseur.id == fournisseurId).balance;
      expect(balance, 0);
    });

    test('CAISSIER cannot record a payment to a supplier', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final fournisseurId = await _seedFournisseur(db);

      expect(
        () => FournisseursService(db).recordPayment(
          actingUser: caissier,
          fournisseurId: fournisseurId,
          montant: 10,
          paymentMode: 'Espèces',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('createReturn on a Crédit purchase takes the stock back out and credits the supplier debt back down, '
        'and cannot be done twice', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final documentId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 6, 1),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);

      final returnId = await service.createReturn(actingUser: gerant, bonEntreeId: documentId);
      final retour = await (db.select(db.documents)..where((d) => d.id.equals(returnId))).getSingle();
      expect(retour.type, 'RETOUR_ACHAT');
      expect(retour.avoirOfId, documentId);
      expect(retour.numero, 1);

      final states = await StockService(db).watchStockState().first;
      expect(states.firstWhere((s) => s.produit.id == produitId).current, 0);

      final movements = await (db.select(db.tiersMovements)..where((t) => t.tiersId.equals(fournisseurId))).get();
      final totalDebit = movements.fold<int>(0, (sum, m) => sum + m.debit);
      final totalCredit = movements.fold<int>(0, (sum, m) => sum + m.credit);
      expect(totalDebit, totalCredit);

      expect(
        () => service.createReturn(actingUser: gerant, bonEntreeId: documentId),
        throwsA(isA<StateError>()),
      );
    });

    test('createReturn on an Espèces purchase posts a cash IN refund', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final documentId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 6, 2),
        paymentMode: 'Espèces',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);
      await service.createReturn(actingUser: gerant, bonEntreeId: documentId);

      final cashIn = await (db.select(db.cashMovements)..where((m) => m.sourceType.equals('RETOUR_ACHAT'))).get();
      expect(cashIn, hasLength(1));
      expect(cashIn.single.type, 'IN');
      expect(cashIn.single.montant, 28000);
    });

    test('createReturn is blocked if part of the delivery was already used elsewhere (stock would go negative)', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final documentId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 6, 3),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);

      // 8 of the 10 units were sold onward: only 2 remain available.
      await db.into(db.stockMovements).insert(
            StockMovementsCompanion.insert(produitId: produitId, type: 'OUT', quantite: 8, date: DateTime(2026, 6, 4)),
          );

      expect(
        () => service.createReturn(actingUser: gerant, bonEntreeId: documentId),
        throwsA(isA<StateError>().having((e) => e.message, 'message', contains('Stock insuffisant'))),
      );
    });

    test('CAISSIER cannot create a return', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final produitId = await _seedProduit(db, stockInitial: 0, stockMin: 0);
      final fournisseurId = await _seedFournisseur(db);
      final service = AchatsService(db);

      final documentId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 6, 5),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);

      expect(
        () => service.createReturn(actingUser: caissier, bonEntreeId: documentId),
        throwsA(isA<StateError>()),
      );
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
          prixAchat: 2800,
          prixVente: 3200,
          tvaRate: 0.19,
          stockInitial: Value(stockInitial),
          stockMin: Value(stockMin),
        ),
      );
}

Future<int> _seedFournisseur(AppDatabase db) {
  return db.into(db.fournisseurs).insert(FournisseursCompanion.insert(nom: 'Fournisseur Test'));
}
