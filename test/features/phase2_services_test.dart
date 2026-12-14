// Service-layer tests for Phase 2: products, stock state/adjustments, and
// purchase entries (Bon d'entrée) including sequential numbering and the
// resulting stock movements.

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/achats/achats_service.dart';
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
          prixAchat: 1000,
          prixVente: 1200,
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
        prixAchat: 1000,
        prixVente: 1200,
        tvaRate: 0.19,
      );
      expect(
        () => service.create(
          actingUser: gerant,
          code: 'PRD-100',
          designation: 'Doublon',
          unite: 'Kg',
          prixAchat: 1000,
          prixVente: 1200,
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
        lines: [
          AchatLineInput(
            produitId: produitId,
            designation: 'Son de blé',
            quantite: 10,
            prixUnitaire: 280000,
            tvaRate: 0.19,
          ),
        ],
      );

      final doc = await (db.select(db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      expect(doc.numero, isNull);
      expect(doc.statut, 'DRAFT');
      expect(doc.totalHt, 2800000);
      expect(doc.totalTva, 532000);
      expect(doc.totalTtc, 3332000);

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
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 280000, tvaRate: 0.19),
        ],
      );
      final secondId = await service.createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 2, 1),
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 5, prixUnitaire: 280000, tvaRate: 0.19),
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
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 280000, tvaRate: 0.19),
        ],
      );
      await service.validate(actingUser: gerant, documentId: documentId);

      expect(
        () => service.updateDraft(
          actingUser: gerant,
          documentId: documentId,
          fournisseurId: fournisseurId,
          date: DateTime(2026, 1, 11),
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
          lines: [
            AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 1, tvaRate: 0),
          ],
        ),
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
          prixAchat: 280000,
          prixVente: 320000,
          tvaRate: 0.19,
          stockInitial: Value(stockInitial),
          stockMin: Value(stockMin),
        ),
      );
}

Future<int> _seedFournisseur(AppDatabase db) {
  return db.into(db.fournisseurs).insert(FournisseursCompanion.insert(nom: 'Fournisseur Test'));
}
