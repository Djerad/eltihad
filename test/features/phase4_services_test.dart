// Service-layer tests for Phase 4: daily milk entry (upsert), collection/
// delivery gap, and breeder statements — including the automatic feed-
// credit compensation (rule 6) through validate -> payment.

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/lait/lait_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  group('LaitService daily entry', () {
    test('saveDailyEntries inserts, updates and clears a row across saves', () async {
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);
      final date = DateTime(2026, 3, 10);

      await service.saveDailyEntries(date: date, entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 10, litresSoir: 8, prixUnitaire: 4500),
      ]);
      var rows = await db.select(db.milkCollections).get();
      expect(rows, hasLength(1));
      expect(rows.single.litresMatin, 10);

      // Re-saving the same (eleveur, date) updates the existing row, not a new one.
      await service.saveDailyEntries(date: date, entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 12, litresSoir: 9, prixUnitaire: 4500),
      ]);
      rows = await db.select(db.milkCollections).get();
      expect(rows, hasLength(1));
      expect(rows.single.litresMatin, 12);

      // Clearing both fields deletes the row.
      await service.saveDailyEntries(date: date, entries: [
        MilkEntryInput(eleveurId: eleveurId, prixUnitaire: 4500),
      ]);
      rows = await db.select(db.milkCollections).get();
      expect(rows, isEmpty);
    });
  });

  group('LaitService gap', () {
    test('computes collected minus delivered over the period', () async {
      final eleveurId = await _seedEleveur(db);
      final laiterieId = await _seedLaiterie(db);
      final service = LaitService(db);

      await service.saveDailyEntries(date: DateTime(2026, 3, 1), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 50, litresSoir: 40, prixUnitaire: 4500),
      ]);
      await service.createDelivery(laiterieId: laiterieId, date: DateTime(2026, 3, 1), litres: 80, prixUnitaire: 5000);

      final gap = await service.watchGap(start: DateTime(2026, 3, 1), end: DateTime(2026, 3, 31));
      expect(gap, 10); // 90 collected - 80 delivered
    });
  });

  group('LaitService statements', () {
    test('generateStatement computes totals from collections in the period', () async {
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 20, litresSoir: 15, prixUnitaire: 4500),
      ]);
      await service.saveDailyEntries(date: DateTime(2026, 3, 10), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 10, litresSoir: 10, prixUnitaire: 6500),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
        primes: 5000,
      );
      final statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();

      expect(statement.totalLitres, 55); // 35 + 20
      expect(statement.montantLait, 35 * 4500 + 20 * 6500);
      expect(statement.primes, 5000);
      expect(statement.deductionAliments, 0); // no feed debt yet
      expect(statement.net, statement.montantLait + 5000);
      expect(statement.statut, 'DRAFT');
    });

    test('deduction_aliments reflects the existing feed-credit balance (rule 6 compensation)', () async {
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'ELEVEUR',
              tiersId: eleveurId,
              date: DateTime(2026, 3, 2),
              debit: const Value(80000),
              libelle: const Value('Aliments à crédit'),
            ),
          );
      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 50, litresSoir: 0, prixUnitaire: 4500),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      final statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();

      expect(statement.montantLait, 50 * 4500);
      expect(statement.deductionAliments, 80000);
      expect(statement.net, 50 * 4500 - 80000);
    });

    test('validate posts the milk credit; payment closes the balance back down', () async {
      final actingUser = await _seedUser(db, role: 'CAISSIER');
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'ELEVEUR',
              tiersId: eleveurId,
              date: DateTime(2026, 3, 2),
              debit: const Value(50000),
              libelle: const Value('Aliments à crédit'),
            ),
          );
      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 100, litresSoir: 0, prixUnitaire: 4500),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      await service.validateStatement(actingUser: actingUser, statementId: statementId);

      var statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.statut, 'VALIDATED');
      expect(statement.net, 100 * 4500 - 50000);

      await service.recordPayment(actingUser: actingUser, statementId: statementId);
      statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.statut, 'PAID');

      final cash = await db.select(db.cashMovements).get();
      expect(cash, hasLength(1));
      expect(cash.single.type, 'OUT');
      expect(cash.single.montant, statement.net);

      // Ledger balance should now be exactly zero: the original debit,
      // the milk credit, and the payment debit all net out.
      final movements = await (db.select(db.tiersMovements)..where((t) => t.tiersId.equals(eleveurId))).get();
      final balance = movements.fold<int>(0, (sum, m) => sum + m.debit - m.credit);
      expect(balance, 0);
    });

    test('a validated statement cannot be edited, deleted, or re-validated', () async {
      final actingUser = await _seedUser(db, role: 'CAISSIER');
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      await service.validateStatement(actingUser: actingUser, statementId: statementId);

      expect(
        () => service.updateDraftStatement(statementId: statementId, primes: 1000),
        throwsA(isA<StateError>()),
      );
      expect(
        () => service.deleteDraftStatement(actingUser: actingUser, statementId: statementId),
        throwsA(isA<StateError>()),
      );
      expect(
        () => service.validateStatement(actingUser: actingUser, statementId: statementId),
        throwsA(isA<StateError>()),
      );
    });

    test('recordPayment requires a VALIDATED statement', () async {
      final actingUser = await _seedUser(db, role: 'CAISSIER');
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      expect(
        () => service.recordPayment(actingUser: actingUser, statementId: statementId),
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

Future<int> _seedEleveur(AppDatabase db) {
  return db.into(db.eleveurs).insert(
        EleveursCompanion.insert(code: 'ELV-${DateTime.now().microsecondsSinceEpoch}', nom: 'Éleveur Test'),
      );
}

Future<int> _seedLaiterie(AppDatabase db) {
  return db.into(db.laiteries).insert(LaiteriesCompanion.insert(nom: 'Laiterie Test'));
}
