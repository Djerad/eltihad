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
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 10, litresSoir: 8, prixUnitaire: 45),
      ]);
      var rows = await db.select(db.milkCollections).get();
      expect(rows, hasLength(1));
      expect(rows.single.litresMatin, 10);

      // Re-saving the same (eleveur, date) updates the existing row, not a new one.
      await service.saveDailyEntries(date: date, entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 12, litresSoir: 9, prixUnitaire: 45),
      ]);
      rows = await db.select(db.milkCollections).get();
      expect(rows, hasLength(1));
      expect(rows.single.litresMatin, 12);

      // Clearing both fields deletes the row.
      await service.saveDailyEntries(date: date, entries: [
        MilkEntryInput(eleveurId: eleveurId, prixUnitaire: 45),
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
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 50, litresSoir: 40, prixUnitaire: 45),
      ]);
      await service.createDelivery(laiterieId: laiterieId, date: DateTime(2026, 3, 1), litres: 80, prixUnitaire: 50);

      final gap = await service.watchGap(start: DateTime(2026, 3, 1), end: DateTime(2026, 3, 31));
      expect(gap, 10); // 90 collected - 80 delivered
    });
  });

  group('LaitService deliveries vs saisie quotidienne', () {
    test('createDelivery rejects a quantity exceeding the milk actually collected', () async {
      final eleveurId = await _seedEleveur(db);
      final laiterieId = await _seedLaiterie(db);
      final service = LaitService(db);

      await service.saveDailyEntries(date: DateTime(2026, 3, 1), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 50, litresSoir: 0, prixUnitaire: 45),
      ]);

      expect(
        () => service.createDelivery(laiterieId: laiterieId, date: DateTime(2026, 3, 1), litres: 51, prixUnitaire: 50),
        throwsA(isA<StateError>()),
      );
      // Exactly the collected amount is allowed.
      await service.createDelivery(laiterieId: laiterieId, date: DateTime(2026, 3, 1), litres: 50, prixUnitaire: 50);
      final deliveries = await db.select(db.milkDeliveries).get();
      expect(deliveries, hasLength(1));

      // Nothing left to deliver now.
      expect(
        () => service.createDelivery(laiterieId: laiterieId, date: DateTime(2026, 3, 2), litres: 1, prixUnitaire: 50),
        throwsA(isA<StateError>()),
      );
    });

    test('updateDelivery allows keeping the same quantity (excludes itself from the available check)', () async {
      final eleveurId = await _seedEleveur(db);
      final laiterieId = await _seedLaiterie(db);
      final service = LaitService(db);

      await service.saveDailyEntries(date: DateTime(2026, 3, 1), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 50, litresSoir: 0, prixUnitaire: 45),
      ]);
      await service.createDelivery(laiterieId: laiterieId, date: DateTime(2026, 3, 1), litres: 50, prixUnitaire: 50);
      final delivery = (await db.select(db.milkDeliveries).get()).single;

      // Editing the note while keeping the same litres must not be
      // rejected just because it's already "fully delivered".
      await service.updateDelivery(delivery.copyWith(note: const Value('ok')));
      final updated = (await db.select(db.milkDeliveries).get()).single;
      expect(updated.note, 'ok');
    });
  });

  group('LaitService statements', () {
    test('generateStatement computes totals from collections in the period', () async {
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 20, litresSoir: 15, prixUnitaire: 45),
      ]);
      await service.saveDailyEntries(date: DateTime(2026, 3, 10), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 10, litresSoir: 10, prixUnitaire: 65),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
        primes: 50,
      );
      final statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();

      expect(statement.totalLitres, 55); // 35 + 20
      expect(statement.montantLait, 35 * 45 + 20 * 65);
      expect(statement.primes, 50);
      expect(statement.deductionAliments, 0); // no feed debt yet
      expect(statement.net, statement.montantLait + 50);
      expect(statement.statut, 'DRAFT');
    });

    test('generateStatement rejects a period overlapping an existing statement for the same breeder', () async {
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );

      // Exact same period again.
      expect(
        () => service.generateStatement(
          eleveurId: eleveurId,
          periodStart: DateTime(2026, 3, 1),
          periodEnd: DateTime(2026, 3, 31),
        ),
        throwsA(isA<StateError>()),
      );
      // Partial overlap (mid-March to mid-April) must be rejected too.
      expect(
        () => service.generateStatement(
          eleveurId: eleveurId,
          periodStart: DateTime(2026, 3, 15),
          periodEnd: DateTime(2026, 4, 15),
        ),
        throwsA(isA<StateError>()),
      );
      // A genuinely later, non-overlapping period is still allowed.
      await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 4, 1),
        periodEnd: DateTime(2026, 4, 30),
      );
      expect(await (db.select(db.milkStatements)..where((s) => s.eleveurId.equals(eleveurId))).get(), hasLength(2));
    });

    test('deduction_aliments reflects the existing feed-credit balance (rule 6 compensation)', () async {
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'ELEVEUR',
              tiersId: eleveurId,
              date: DateTime(2026, 3, 2),
              debit: const Value(800),
              libelle: const Value('Aliments à crédit'),
            ),
          );
      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 50, litresSoir: 0, prixUnitaire: 45),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      final statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();

      expect(statement.montantLait, 50 * 45);
      expect(statement.deductionAliments, 800);
      expect(statement.net, 50 * 45 - 800);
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
              debit: const Value(500),
              libelle: const Value('Aliments à crédit'),
            ),
          );
      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 100, litresSoir: 0, prixUnitaire: 45),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      await service.validateStatement(actingUser: actingUser, statementId: statementId);

      var statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.statut, 'VALIDATED');
      expect(statement.net, 100 * 45 - 500);

      await service.recordPayment(actingUser: actingUser, statementId: statementId, paymentMode: 'Espèces');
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

    test('a validated statement cannot be edited or re-validated, and CAISSIER cannot delete it', () async {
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
        () => service.updateDraftStatement(statementId: statementId, primes: 10),
        throwsA(isA<StateError>()),
      );
      // Deleting a non-draft statement is an ADMIN/GERANT action.
      expect(
        () => service.deleteStatement(actingUser: actingUser, statementId: statementId),
        throwsA(isA<StateError>()),
      );
      expect(
        () => service.validateStatement(actingUser: actingUser, statementId: statementId),
        throwsA(isA<StateError>()),
      );
    });

    test('ADMIN can delete a VALIDATED statement, fully reversing its ledger credits', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db);
      final clientId = await _seedLinkedClient(db, eleveurId: eleveurId);
      final service = LaitService(db);

      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'CLIENT',
              tiersId: clientId,
              date: DateTime(2026, 3, 2),
              debit: const Value(300),
              libelle: const Value('Vente aliments à crédit'),
            ),
          );
      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 100, litresSoir: 0, prixUnitaire: 45),
      ]);
      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      await service.validateStatement(actingUser: admin, statementId: statementId);

      // Sanity check: the credits really were posted before deleting (the
      // original 300 debit, plus the ELEVEUR and CLIENT compensation
      // credits from validation).
      expect(await db.select(db.tiersMovements).get(), hasLength(3));

      await service.deleteStatement(actingUser: admin, statementId: statementId);

      expect(
        await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingleOrNull(),
        isNull,
      );
      // Both the ELEVEUR credit and the CLIENT compensation credit must
      // be gone — but the original feed debit (not caused by this
      // statement) must NOT be touched: deleting the statement undoes
      // its own compensation, restoring the debt as still outstanding.
      final remaining = await db.select(db.tiersMovements).get();
      expect(remaining, hasLength(1));
      expect(remaining.single.libelle, 'Vente aliments à crédit');
    });

    test('ADMIN can delete a PAID statement, reversing the cash movement too', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 100, litresSoir: 0, prixUnitaire: 45),
      ]);
      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      await service.validateStatement(actingUser: admin, statementId: statementId);
      await service.recordPayment(actingUser: admin, statementId: statementId, paymentMode: 'Espèces');
      expect(await db.select(db.cashMovements).get(), isNotEmpty);

      await service.deleteStatement(actingUser: admin, statementId: statementId);

      expect(await db.select(db.cashMovements).get(), isEmpty);
      expect(await db.select(db.tiersMovements).get(), isEmpty);
    });

    test('validate also compensates feed debt on the breeder\'s linked client account (rule 6)', () async {
      final actingUser = await _seedUser(db, role: 'CAISSIER');
      final eleveurId = await _seedEleveur(db);
      final clientId = await _seedLinkedClient(db, eleveurId: eleveurId);
      final service = LaitService(db);

      // Feed bought on credit is recorded against the linked CLIENT
      // ledger by Ventes, not the ELEVEUR ledger.
      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'CLIENT',
              tiersId: clientId,
              date: DateTime(2026, 3, 2),
              debit: const Value(300),
              libelle: const Value('Vente aliments à crédit'),
            ),
          );
      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 100, litresSoir: 0, prixUnitaire: 45),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      final statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.deductionAliments, 300);
      expect(statement.net, 100 * 45 - 300);

      await service.validateStatement(actingUser: actingUser, statementId: statementId);

      // The client's own balance must now be settled, not still owed —
      // otherwise it would be deducted again on the next statement.
      final clientMovements = await (db.select(db.tiersMovements)
            ..where((t) => t.tiersType.equals('CLIENT') & t.tiersId.equals(clientId)))
          .get();
      final clientBalance = clientMovements.fold<int>(0, (sum, m) => sum + m.debit - m.credit);
      expect(clientBalance, 0);
    });

    test('when net goes negative, only the covered part of the client debt is compensated '
        '— the rest stays owed in Clients, matching -net', () async {
      final actingUser = await _seedUser(db, role: 'CAISSIER');
      final eleveurId = await _seedEleveur(db);
      final clientId = await _seedLinkedClient(db, eleveurId: eleveurId);
      final service = LaitService(db);

      // Feed debt (2000) far exceeds what this period's milk is worth.
      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'CLIENT',
              tiersId: clientId,
              date: DateTime(2026, 3, 2),
              debit: const Value(2000),
              libelle: const Value('Vente aliments à crédit'),
            ),
          );
      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 10, litresSoir: 0, prixUnitaire: 45),
      ]);

      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      var statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.montantLait, 10 * 45); // 450
      expect(statement.deductionAliments, 2000);
      expect(statement.net, 10 * 45 - 2000); // -1550

      await service.validateStatement(actingUser: actingUser, statementId: statementId);
      statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();

      final clientMovements = await (db.select(db.tiersMovements)
            ..where((t) => t.tiersType.equals('CLIENT') & t.tiersId.equals(clientId)))
          .get();
      final clientBalance = clientMovements.fold<int>(0, (sum, m) => sum + m.debit - m.credit);
      // The Clients tab must still show exactly what's left unpaid — the
      // same amount the statement's net shows as owed (-net) — not 0.
      expect(clientBalance, -statement.net);
      expect(clientBalance, 1550);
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
        () => service.recordPayment(actingUser: actingUser, statementId: statementId, paymentMode: 'Espèces'),
        throwsA(isA<StateError>()),
      );
    });

    test('recordPayment only posts a cash movement for Espèces', () async {
      final actingUser = await _seedUser(db, role: 'CAISSIER');
      final eleveurId = await _seedEleveur(db);
      final service = LaitService(db);

      await service.saveDailyEntries(date: DateTime(2026, 3, 5), entries: [
        MilkEntryInput(eleveurId: eleveurId, litresMatin: 100, litresSoir: 0, prixUnitaire: 45),
      ]);
      final statementId = await service.generateStatement(
        eleveurId: eleveurId,
        periodStart: DateTime(2026, 3, 1),
        periodEnd: DateTime(2026, 3, 31),
      );
      await service.validateStatement(actingUser: actingUser, statementId: statementId);
      await service.recordPayment(actingUser: actingUser, statementId: statementId, paymentMode: 'Virement');

      final statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.statut, 'PAID');
      // No money left the physical till for a bank transfer.
      expect(await db.select(db.cashMovements).get(), isEmpty);
      // But the breeder's own ledger is still closed either way.
      final movements = await (db.select(db.tiersMovements)..where((t) => t.tiersId.equals(eleveurId))).get();
      final balance = movements.fold<int>(0, (sum, m) => sum + m.debit - m.credit);
      expect(balance, 0);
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

Future<int> _seedLinkedClient(AppDatabase db, {required int eleveurId}) {
  return db.into(db.clients).insert(
        ClientsCompanion.insert(
          code: 'CLI-${DateTime.now().microsecondsSinceEpoch}',
          nom: 'Éleveur Test',
          isEleveurId: Value(eleveurId),
        ),
      );
}
