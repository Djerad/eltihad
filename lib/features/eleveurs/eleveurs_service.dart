import 'package:drift/drift.dart';

import '../../core/calculations/rib.dart';
import '../../database/app_database.dart';

/// CRUD for breeders. Create/edit/delete are restricted to ADMIN/GERANT
/// (CAISSIER is data entry only, see CLAUDE.md roles); checked here, not
/// only hidden in the UI.
///
/// RIB is validated here too (not just in the form), per the bank
/// transfer feature's requirement to "validate the format on both
/// frontend and backend" and "prevent invalid RIB values" — it stays
/// optional (null) since existing breeders aren't required to have one,
/// but whenever a value IS provided, it must be exactly 20 digits.
class EleveursService {
  EleveursService(this._db);

  final AppDatabase _db;

  Stream<List<Eleveur>> watchAll() {
    final query = _db.select(_db.eleveurs)..orderBy([(e) => OrderingTerm.asc(e.nom)]);
    return query.watch();
  }

  Future<void> create({
    required User actingUser,
    required String code,
    required String nom,
    String? prenom,
    String? carteFellah,
    String? nif,
    String? article,
    String? telephone,
    String? adresse,
    String? rib,
    String? compteType,
  }) async {
    _requireManager(actingUser);
    final cleanRib = _validatedRibOrThrow(rib);
    try {
      await _db.into(_db.eleveurs).insert(
            EleveursCompanion.insert(
              code: code.trim(),
              nom: nom.trim(),
              prenom: Value(_blankToNull(prenom)),
              carteFellah: Value(_blankToNull(carteFellah)),
              nif: Value(_blankToNull(nif)),
              article: Value(_blankToNull(article)),
              telephone: Value(_blankToNull(telephone)),
              adresse: Value(_blankToNull(adresse)),
              rib: Value(cleanRib),
              compteType: Value(cleanRib == null ? null : _blankToNull(compteType)),
            ),
          );
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Ce code existe déjà.'));
    }
  }

  Future<void> update({required User actingUser, required Eleveur eleveur}) async {
    _requireManager(actingUser);
    _validatedRibOrThrow(eleveur.rib);
    try {
      await _db.update(_db.eleveurs).replace(eleveur);
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Ce code existe déjà.'));
    }
  }

  /// Returns the trimmed RIB, or null if blank. Throws if a non-blank
  /// value isn't exactly 20 digits (section 2: "validate the format...
  /// prevent invalid RIB values").
  String? _validatedRibOrThrow(String? rib) {
    final clean = _blankToNull(rib);
    if (clean == null) return null;
    if (!isValidRib(clean)) {
      throw StateError('Le RIB doit contenir exactement 20 chiffres.');
    }
    return clean;
  }

  Future<void> delete({required User actingUser, required int id}) async {
    _requireManager(actingUser);
    try {
      await _db.transaction(() async {
        await (_db.delete(_db.eleveurs)..where((e) => e.id.equals(id))).go();
        await _db.into(_db.auditLog).insert(
              AuditLogCompanion.insert(
                userId: Value(actingUser.id),
                action: 'DELETE',
                entity: const Value('eleveurs'),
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

  String? _blankToNull(String? value) => (value == null || value.trim().isEmpty) ? null : value.trim();

  String _friendlyError(Object e, {required String duplicateMessage}) {
    final msg = e.toString();
    if (duplicateMessage.isNotEmpty && msg.contains('UNIQUE constraint failed')) return duplicateMessage;
    if (msg.contains('FOREIGN KEY constraint failed')) {
      return 'Impossible de supprimer : des données y sont liées.';
    }
    return 'Une erreur est survenue.';
  }
}
