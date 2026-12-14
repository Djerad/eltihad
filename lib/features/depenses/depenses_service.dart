import 'package:drift/drift.dart';

import '../../database/app_database.dart';

/// Expense payment modes. No Crédit here (unlike sales) — an expense is
/// money the coop pays out now; it does not create a third-party debt.
const expensePaymentModes = ['Espèces', 'Chèque', 'Virement'];

/// An expense with its category name, for the list screen.
class ExpenseSummary {
  const ExpenseSummary({required this.expense, required this.categoryNom});

  final Expense expense;
  final String categoryNom;
}

/// Expense categories (ADMIN/GERANT config) and expenses (CAISSIER data
/// entry, per CLAUDE.md roles — explicitly listed alongside milk/sales).
/// An Espèces expense also posts a `cash_movements` OUT, mirroring how a
/// sale posts a cash-in.
class DepensesService {
  DepensesService(this._db);

  final AppDatabase _db;

  // ---------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------

  Stream<List<ExpenseCategory>> watchCategories() {
    final query = _db.select(_db.expenseCategories)..orderBy([(c) => OrderingTerm.asc(c.nom)]);
    return query.watch();
  }

  Future<void> createCategory({required User actingUser, required String nom}) async {
    _requireManager(actingUser);
    try {
      await _db.into(_db.expenseCategories).insert(ExpenseCategoriesCompanion.insert(nom: nom.trim()));
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Cette catégorie existe déjà.'));
    }
  }

  Future<void> deleteCategory({required User actingUser, required int id}) async {
    _requireManager(actingUser);
    try {
      await _db.transaction(() async {
        await (_db.delete(_db.expenseCategories)..where((c) => c.id.equals(id))).go();
        await _logAudit(actingUser.id, 'DELETE', 'expense_categories', id);
      });
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: ''));
    }
  }

  // ---------------------------------------------------------------------
  // Expenses
  // ---------------------------------------------------------------------

  Stream<List<ExpenseSummary>> watchAll() {
    final query = _db.select(_db.expenses).join([
      innerJoin(_db.expenseCategories, _db.expenseCategories.id.equalsExp(_db.expenses.categoryId)),
    ])
      ..orderBy([OrderingTerm.desc(_db.expenses.date)]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              ExpenseSummary(
                expense: row.readTable(_db.expenses),
                categoryNom: row.readTable(_db.expenseCategories).nom,
              ),
          ],
        );
  }

  Future<void> create({
    required User actingUser,
    required int categoryId,
    required DateTime date,
    required int montant,
    String? libelle,
    required String paymentMode,
  }) async {
    if (montant <= 0) {
      throw StateError('Le montant doit être positif.');
    }
    await _db.transaction(() async {
      final expenseId = await _db.into(_db.expenses).insert(
            ExpensesCompanion.insert(
              categoryId: categoryId,
              date: date,
              montant: montant,
              libelle: Value(_blankToNull(libelle)),
              paymentMode: Value(paymentMode),
              userId: actingUser.id,
            ),
          );
      if (paymentMode == 'Espèces') {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: date,
                type: 'OUT',
                montant: montant,
                sourceType: const Value('EXPENSE'),
                sourceId: Value(expenseId),
                libelle: Value(_blankToNull(libelle)),
                userId: actingUser.id,
              ),
            );
      }
      await _logAudit(actingUser.id, 'CREATE', 'expenses', expenseId);
    });
  }

  Future<void> delete({required User actingUser, required int id}) async {
    await _db.transaction(() async {
      await (_db.delete(_db.cashMovements)
            ..where((m) => m.sourceType.equals('EXPENSE') & m.sourceId.equals(id)))
          .go();
      await (_db.delete(_db.expenses)..where((e) => e.id.equals(id))).go();
      await _logAudit(actingUser.id, 'DELETE', 'expenses', id);
    });
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  String? _blankToNull(String? value) => (value == null || value.trim().isEmpty) ? null : value.trim();

  String _friendlyError(Object e, {required String duplicateMessage}) {
    final msg = e.toString();
    if (duplicateMessage.isNotEmpty && msg.contains('UNIQUE constraint failed')) return duplicateMessage;
    if (msg.contains('FOREIGN KEY constraint failed')) {
      return 'Impossible de supprimer : des dépenses y sont liées.';
    }
    return 'Une erreur est survenue.';
  }

  Future<void> _logAudit(int userId, String action, String entity, int entityId) {
    return _db.into(_db.auditLog).insert(
          AuditLogCompanion.insert(
            userId: Value(userId),
            action: action,
            entity: Value(entity),
            entityId: Value(entityId),
          ),
        );
  }
}
