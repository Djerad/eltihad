import 'package:drift/drift.dart';

import '../../database/app_database.dart';

/// CRUD for dairies. Create/edit/delete are restricted to ADMIN/GERANT
/// (see CLAUDE.md roles); checked here, not only hidden in the UI.
class LaiteriesService {
  LaiteriesService(this._db);

  final AppDatabase _db;

  Stream<List<Laiterie>> watchAll() {
    final query = _db.select(_db.laiteries)..orderBy([(l) => OrderingTerm.asc(l.nom)]);
    return query.watch();
  }

  Future<void> create({
    required User actingUser,
    required String nom,
    String? adresse,
    String? telephone,
  }) async {
    _requireManager(actingUser);
    try {
      await _db.into(_db.laiteries).insert(
            LaiteriesCompanion.insert(
              nom: nom.trim(),
              adresse: Value(_blankToNull(adresse)),
              telephone: Value(_blankToNull(telephone)),
            ),
          );
    } catch (e) {
      throw StateError(_friendlyError(e));
    }
  }

  Future<void> update({required User actingUser, required Laiterie laiterie}) async {
    _requireManager(actingUser);
    try {
      await _db.update(_db.laiteries).replace(laiterie);
    } catch (e) {
      throw StateError(_friendlyError(e));
    }
  }

  Future<void> delete({required User actingUser, required int id}) async {
    _requireManager(actingUser);
    try {
      await _db.transaction(() async {
        await (_db.delete(_db.laiteries)..where((l) => l.id.equals(id))).go();
        await _db.into(_db.auditLog).insert(
              AuditLogCompanion.insert(
                userId: Value(actingUser.id),
                action: 'DELETE',
                entity: const Value('laiteries'),
                entityId: Value(id),
              ),
            );
      });
    } catch (e) {
      throw StateError(_friendlyError(e));
    }
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  String? _blankToNull(String? value) => (value == null || value.trim().isEmpty) ? null : value.trim();

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('FOREIGN KEY constraint failed')) {
      return 'Impossible de supprimer : des données y sont liées.';
    }
    return 'Une erreur est survenue.';
  }
}
