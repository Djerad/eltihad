import 'package:bcrypt/bcrypt.dart';
import 'package:drift/drift.dart';

import '../../database/app_database.dart';

/// Cooperative settings (key/value), tax brackets, and user management.
/// Grouped in one service because they are all ADMIN-only "settings"
/// concerns (see CLAUDE.md roles and architecture rules: one service per
/// feature). Role checks happen here, not only in the UI.
class SettingsService {
  SettingsService(this._db);

  final AppDatabase _db;

  // ---------------------------------------------------------------------
  // Cooperative settings (generic key/value)
  // ---------------------------------------------------------------------

  Stream<Map<String, String>> watchSettings() {
    return _db.select(_db.settings).watch().map(
          (rows) => {for (final row in rows) row.key: row.value ?? ''},
        );
  }

  /// Upserts every entry. Empty values are still stored (so a field can be
  /// cleared), keys are never deleted.
  Future<void> saveSettings(Map<String, String> values) async {
    await _db.batch((batch) {
      for (final entry in values.entries) {
        batch.insert(
          _db.settings,
          SettingsCompanion.insert(key: entry.key, value: Value(entry.value)),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  // ---------------------------------------------------------------------
  // Product units (configurable list shown in the produit form's unit
  // dropdown) — same simple named-list shape as expense categories.
  // ---------------------------------------------------------------------

  Stream<List<ProduitUnite>> watchUnites() {
    final query = _db.select(_db.produitUnites)..orderBy([(u) => OrderingTerm.asc(u.nom)]);
    return query.watch();
  }

  Future<void> createUnite({required User actingUser, required String nom}) async {
    _requireAdmin(actingUser);
    try {
      await _db.into(_db.produitUnites).insert(ProduitUnitesCompanion.insert(nom: nom.trim()));
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Cette unité existe déjà.'));
    }
  }

  Future<void> deleteUnite({required User actingUser, required int id}) async {
    _requireAdmin(actingUser);
    try {
      await _db.transaction(() async {
        await (_db.delete(_db.produitUnites)..where((u) => u.id.equals(id))).go();
        await _logAudit(actingUser.id, 'DELETE', 'produit_unites', id);
      });
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: ''));
    }
  }

  // ---------------------------------------------------------------------
  // Tax brackets (TVA / TIMBRE)
  // ---------------------------------------------------------------------

  Stream<List<TaxBracket>> watchTaxBrackets() {
    final query = _db.select(_db.taxBrackets)
      ..orderBy([(t) => OrderingTerm.asc(t.type), (t) => OrderingTerm.asc(t.minAmount)]);
    return query.watch();
  }

  Future<void> createTaxBracket({
    required String type,
    required int minAmount,
    int? maxAmount,
    required double rate,
  }) async {
    await _db.into(_db.taxBrackets).insert(
          TaxBracketsCompanion.insert(
            type: type,
            minAmount: minAmount,
            maxAmount: Value(maxAmount),
            rate: rate,
          ),
        );
  }

  Future<void> updateTaxBracket(TaxBracket bracket) async {
    await _db.update(_db.taxBrackets).replace(bracket);
  }

  Future<void> deleteTaxBracket(int id, {required User actingUser}) async {
    await _db.transaction(() async {
      await (_db.delete(_db.taxBrackets)..where((t) => t.id.equals(id))).go();
      await _logAudit(actingUser.id, 'DELETE', 'tax_brackets', id);
    });
  }

  // ---------------------------------------------------------------------
  // Users (ADMIN only)
  // ---------------------------------------------------------------------

  Stream<List<User>> watchUsers() {
    final query = _db.select(_db.users)..orderBy([(u) => OrderingTerm.asc(u.username)]);
    return query.watch();
  }

  Future<void> createUser({
    required User actingUser,
    required String username,
    required String password,
    required String fullName,
    required String role,
  }) async {
    _requireAdmin(actingUser);
    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    try {
      await _db.into(_db.users).insert(
            UsersCompanion.insert(
              username: username.trim(),
              passwordHash: hash,
              fullName: fullName.trim(),
              role: role,
            ),
          );
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Cet identifiant existe déjà.'));
    }
  }

  Future<void> updateUser({
    required User actingUser,
    required int id,
    required String fullName,
    required String role,
    required bool active,
    String? newPassword,
  }) async {
    _requireAdmin(actingUser);
    final companion = UsersCompanion(
      fullName: Value(fullName.trim()),
      role: Value(role),
      active: Value(active),
      passwordHash: (newPassword != null && newPassword.isNotEmpty)
          ? Value(BCrypt.hashpw(newPassword, BCrypt.gensalt()))
          : const Value.absent(),
    );
    await (_db.update(_db.users)..where((u) => u.id.equals(id))).write(companion);
  }

  Future<void> deleteUser({required User actingUser, required int id}) async {
    _requireAdmin(actingUser);
    if (actingUser.id == id) {
      throw StateError('Vous ne pouvez pas supprimer votre propre compte.');
    }
    await _db.transaction(() async {
      await (_db.delete(_db.users)..where((u) => u.id.equals(id))).go();
      await _logAudit(actingUser.id, 'DELETE', 'users', id);
    });
  }

  void _requireAdmin(User actingUser) {
    if (actingUser.role != 'ADMIN') {
      throw StateError("Action réservée à l'administrateur.");
    }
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

  String _friendlyError(Object e, {required String duplicateMessage}) {
    if (e.toString().contains('UNIQUE constraint failed')) return duplicateMessage;
    return 'Une erreur est survenue.';
  }
}
