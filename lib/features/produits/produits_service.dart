import 'package:drift/drift.dart';

import '../../database/app_database.dart';

/// Valid values for `produits.unite` (CLAUDE.md Phase 2: Qx / Sac 50kg / Kg).
const List<String> produitUnites = ['Qx', 'Sac 50kg', 'Kg'];

/// CRUD for feed/livestock products. Create/edit/delete are restricted to
/// ADMIN/GERANT (CAISSIER is data entry only, see CLAUDE.md roles); checked
/// here, not only hidden in the UI.
class ProduitsService {
  ProduitsService(this._db);

  final AppDatabase _db;

  Stream<List<Produit>> watchAll() {
    final query = _db.select(_db.produits)..orderBy([(p) => OrderingTerm.asc(p.designation)]);
    return query.watch();
  }

  Future<void> create({
    required User actingUser,
    required String code,
    required String designation,
    required String unite,
    required int prixAchat,
    required int prixVente,
    required double tvaRate,
    double stockInitial = 0,
    double stockMin = 0,
  }) async {
    _requireManager(actingUser);
    try {
      await _db.into(_db.produits).insert(
            ProduitsCompanion.insert(
              code: code.trim(),
              designation: designation.trim(),
              unite: unite,
              prixAchat: prixAchat,
              prixVente: prixVente,
              tvaRate: tvaRate,
              stockInitial: Value(stockInitial),
              stockMin: Value(stockMin),
            ),
          );
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Ce code existe déjà.'));
    }
  }

  Future<void> update({required User actingUser, required Produit produit}) async {
    _requireManager(actingUser);
    try {
      await _db.update(_db.produits).replace(produit);
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Ce code existe déjà.'));
    }
  }

  Future<void> delete({required User actingUser, required int id}) async {
    _requireManager(actingUser);
    try {
      await _db.transaction(() async {
        await (_db.delete(_db.produits)..where((p) => p.id.equals(id))).go();
        await _db.into(_db.auditLog).insert(
              AuditLogCompanion.insert(
                userId: Value(actingUser.id),
                action: 'DELETE',
                entity: const Value('produits'),
                entityId: Value(id),
              ),
            );
      });
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: ''));
    }
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  String _friendlyError(Object e, {required String duplicateMessage}) {
    final msg = e.toString();
    if (duplicateMessage.isNotEmpty && msg.contains('UNIQUE constraint failed')) return duplicateMessage;
    if (msg.contains('FOREIGN KEY constraint failed')) {
      return 'Impossible de supprimer : ce produit a des mouvements de stock ou documents liés.';
    }
    return 'Une erreur est survenue.';
  }
}
