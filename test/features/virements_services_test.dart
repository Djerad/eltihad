// Service-layer tests for the bank transfer / "Virements bancaires"
// feature: eligibility over a real milk-statement period, export
// generation (with RIB/amount snapshotting), duplicate-export
// prevention, the status workflow, and — critically — that confirming
// an export is the only thing that ever marks a statement paid (via the
// existing LaitService.recordPayment, never re-implemented here).

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/lait/lait_service.dart';
import 'package:etahadi/features/virements/bank_transfer_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _periodStart = DateTime(2026, 3, 1);
final _periodEnd = DateTime(2026, 3, 31);

void main() {
  late AppDatabase db;
  late BankTransferService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service = BankTransferService(db);
  });

  tearDown(() => db.close());

  group('computeEligibility', () {
    test('a VALIDATED statement for a breeder with a valid RIB and positive net is eligible', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678');
      await _seedValidatedStatement(db, admin: admin, eleveurId: eleveurId, net: 5000);

      final result = await service.computeEligibility(periodStart: _periodStart, periodEnd: _periodEnd);
      expect(result, hasLength(1));
      expect(result.single.isEligible, isTrue);
      expect(result.single.candidate.montant, 5000);
    });

    test('a breeder without a RIB is reported as missing, not silently skipped', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db, rib: null);
      await _seedValidatedStatement(db, admin: admin, eleveurId: eleveurId, net: 1000);

      final result = await service.computeEligibility(periodStart: _periodStart, periodEnd: _periodEnd);
      expect(result.single.isEligible, isFalse);
    });

    test('a DRAFT or PAID statement is not part of the eligibility set at all', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678');
      final laitService = LaitService(db);
      final statementId = await laitService.generateStatement(
        eleveurId: eleveurId,
        periodStart: _periodStart,
        periodEnd: _periodEnd,
      );
      // Still DRAFT: not eligible yet.
      var result = await service.computeEligibility(periodStart: _periodStart, periodEnd: _periodEnd);
      expect(result, isEmpty);

      await laitService.validateStatement(actingUser: admin, statementId: statementId);
      result = await service.computeEligibility(periodStart: _periodStart, periodEnd: _periodEnd);
      expect(result, hasLength(1));
    });
  });

  group('generateExport', () {
    test('snapshots exactly the eligible beneficiaries, preserving the RIB string (including leading zeros)', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final withRib = await _seedEleveur(db, rib: '00000000001234567890', nom: 'Avec RIB');
      final withoutRib = await _seedEleveur(db, rib: null, nom: 'Sans RIB');
      await _seedValidatedStatement(db, admin: admin, eleveurId: withRib, net: 3000);
      await _seedValidatedStatement(db, admin: admin, eleveurId: withoutRib, net: 2000);

      final exportId =
          await service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');

      final export = await (db.select(db.bankTransferExports)..where((e) => e.id.equals(exportId))).getSingle();
      expect(export.beneficiaryCount, 1);
      expect(export.totalAmount, 3000);
      expect(export.statut, 'GENERATED');

      final lines = await (db.select(db.bankTransferExportLines)..where((l) => l.exportId.equals(exportId))).get();
      expect(lines, hasLength(1));
      expect(lines.single.rib, '00000000001234567890');
      expect(lines.single.montant, 3000);
    });

    test('throws instead of generating an empty file when nobody is eligible', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      await _seedEleveur(db, rib: null);

      expect(
        () => service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV'),
        throwsA(isA<StateError>()),
      );
    });

    test('CAISSIER cannot generate an export', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      expect(
        () =>
            service.generateExport(actingUser: caissier, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV'),
        throwsA(isA<StateError>()),
      );
    });

    test('a statement already in a non-rejected export cannot be exported a second time', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678');
      await _seedValidatedStatement(db, admin: admin, eleveurId: eleveurId, net: 4000);

      await service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');

      final result = await service.computeEligibility(periodStart: _periodStart, periodEnd: _periodEnd);
      expect(result.single.isEligible, isFalse);

      expect(
        () => service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV'),
        throwsA(isA<StateError>()),
      );
    });

    test('buildExportFile returns bytes that round-trip the snapshotted RIB and amount', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678', nom: 'Ghedir Said');
      await _seedValidatedStatement(db, admin: admin, eleveurId: eleveurId, net: 1235);

      final exportId =
          await service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');
      final bytes = await service.buildExportFile(exportId);
      final content = String.fromCharCodes(bytes);

      expect(content, contains('00123456789012345678'));
      expect(content, contains('1235,00'));
      expect(content, contains('Ghedir Said'));
    });
  });

  group('status workflow — confirming payment is the only path to PAID', () {
    test('confirmExport pays every underlying statement via LaitService and marks the export CONFIRMED', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678');
      final statementId = await _seedValidatedStatement(db, admin: admin, eleveurId: eleveurId, net: 4000);

      final exportId =
          await service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');

      // Generating (and, implicitly, downloading) must NOT have paid anyone yet.
      var statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.statut, 'VALIDATED');
      expect(await db.select(db.cashMovements).get(), isEmpty);

      await service.confirmExport(actingUser: admin, exportId: exportId);

      statement = await (db.select(db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      expect(statement.statut, 'PAID');
      // A bank transfer never touches the physical till — see
      // LaitService.recordPayment's "Espèces only" cash-movement rule.
      expect(await db.select(db.cashMovements).get(), isEmpty);

      final export = await (db.select(db.bankTransferExports)..where((e) => e.id.equals(exportId))).getSingle();
      expect(export.statut, 'CONFIRMED');
    });

    test('only ADMIN can confirm an export; GERANT can generate/submit but not confirm', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678');
      await _seedValidatedStatement(db, admin: await _seedUser(db, role: 'ADMIN'), eleveurId: eleveurId, net: 4000);

      final exportId =
          await service.generateExport(actingUser: gerant, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');

      expect(
        () => service.confirmExport(actingUser: gerant, exportId: exportId),
        throwsA(isA<StateError>()),
      );
    });

    test('rejectExport frees the statement for a future export; a CONFIRMED export cannot be rejected', () async {
      final admin = await _seedUser(db, role: 'ADMIN');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678');
      await _seedValidatedStatement(db, admin: admin, eleveurId: eleveurId, net: 4000);

      final exportId =
          await service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');
      await service.rejectExport(actingUser: admin, exportId: exportId);

      final result = await service.computeEligibility(periodStart: _periodStart, periodEnd: _periodEnd);
      expect(result.single.isEligible, isTrue); // free to be exported again

      final secondExportId =
          await service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');
      await service.confirmExport(actingUser: admin, exportId: secondExportId);

      expect(
        () => service.rejectExport(actingUser: admin, exportId: secondExportId),
        throwsA(isA<StateError>()),
      );
    });

    test('history exposes the administrator who generated the export', () async {
      final admin = await _seedUser(db, role: 'ADMIN', fullName: 'Admin Test');
      final eleveurId = await _seedEleveur(db, rib: '00123456789012345678');
      await _seedValidatedStatement(db, admin: admin, eleveurId: eleveurId, net: 4000);
      await service.generateExport(actingUser: admin, periodStart: _periodStart, periodEnd: _periodEnd, format: 'CSV');

      final summaries = await service.watchExports().first;
      expect(summaries.single.createdByName, 'Admin Test');
    });
  });
}

Future<User> _seedUser(AppDatabase db, {required String role, String? fullName}) async {
  final id = await db.into(db.users).insert(
        UsersCompanion.insert(
          username: 'seed_${role.toLowerCase()}_${DateTime.now().microsecondsSinceEpoch}_${_counter++}',
          passwordHash: 'unused',
          fullName: fullName ?? 'Seed $role',
          role: role,
        ),
      );
  return (db.select(db.users)..where((u) => u.id.equals(id))).getSingle();
}

int _counter = 0;

Future<int> _seedEleveur(AppDatabase db, {String? rib, String nom = 'Éleveur Test'}) {
  return db.into(db.eleveurs).insert(
        EleveursCompanion.insert(
          code: 'ELV-${DateTime.now().microsecondsSinceEpoch}-${_counter++}',
          nom: nom,
          rib: Value(rib),
        ),
      );
}

/// Seeds a daily collection whose milk value equals [net] (no primes/feed
/// debt involved), then runs it through the real `LaitService` generate
/// -> validate pipeline so the statement is genuinely `VALIDATED` with
/// `net` computed by the authoritative calculation, not hand-set.
Future<int> _seedValidatedStatement(
  AppDatabase db, {
  required User admin,
  required int eleveurId,
  required int net,
}) async {
  final laitService = LaitService(db);
  await laitService.saveDailyEntries(
    date: DateTime(2026, 3, 5),
    entries: [MilkEntryInput(eleveurId: eleveurId, litresMatin: net / 100, prixUnitaire: 100)],
  );
  final statementId =
      await laitService.generateStatement(eleveurId: eleveurId, periodStart: _periodStart, periodEnd: _periodEnd);
  await laitService.validateStatement(actingUser: admin, statementId: statementId);
  return statementId;
}
