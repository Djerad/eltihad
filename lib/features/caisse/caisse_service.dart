import 'package:drift/drift.dart';

import '../../core/calculations/finance.dart';
import '../../database/app_database.dart';

/// Cash register. The balance is never stored, always computed from
/// `cash_movements` (CLAUDE.md rule 1's principle, applied to cash).
/// Sales/expenses/milk payments post their own movements automatically;
/// manual IN/OUT (e.g. owner capital, bank deposit) is reserved to
/// ADMIN/GERANT — CLAUDE.md roles lists CAISSIER's data-entry scope as
/// "milk, sales, expenses" only, not free-form cash adjustments.
class CaisseService {
  CaisseService(this._db);

  final AppDatabase _db;

  Stream<List<CashMovement>> watchMovements() {
    final query = _db.select(_db.cashMovements)..orderBy([(m) => OrderingTerm.desc(m.date)]);
    return query.watch();
  }

  Stream<int> watchBalance() {
    return watchMovements().map(
      (movements) => computeCashBalance([for (final m in movements) CashMovementAmount(type: m.type, montant: m.montant)]),
    );
  }

  Future<void> createManualMovement({
    required User actingUser,
    required String type,
    required int montant,
    required String libelle,
  }) async {
    _requireManager(actingUser);
    if (montant <= 0) {
      throw StateError('Le montant doit être positif.');
    }
    await _db.transaction(() async {
      final id = await _db.into(_db.cashMovements).insert(
            CashMovementsCompanion.insert(
              date: DateTime.now(),
              type: type,
              montant: montant,
              sourceType: const Value('MANUEL'),
              libelle: Value(libelle.trim().isEmpty ? null : libelle.trim()),
              userId: actingUser.id,
            ),
          );
      await _db.into(_db.auditLog).insert(
            AuditLogCompanion.insert(
              userId: Value(actingUser.id),
              action: 'CREATE',
              entity: const Value('cash_movements'),
              entityId: Value(id),
            ),
          );
    });
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }
}
