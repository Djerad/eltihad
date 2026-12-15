import 'package:drift/drift.dart';

import '../../core/calculations/rib.dart';
import '../../core/utils/next_code.dart';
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
///
/// Every new breeder also gets a linked `Client` row (`is_eleveur_id`),
/// created atomically alongside it: a breeder who later takes feed on
/// credit needs that Client record for the ledger/compensation (CLAUDE.md
/// rule 6) to apply, and requiring someone to remember to create it by
/// hand later was error-prone. The mirrored fields are a one-time copy at
/// creation, not kept in sync afterwards — editing the breeder does not
/// touch the linked client.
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
    final cleanNom = nom.trim();
    final cleanPrenom = _blankToNull(prenom);
    final cleanCarteFellah = _blankToNull(carteFellah);
    final cleanNif = _blankToNull(nif);
    final cleanArticle = _blankToNull(article);
    final cleanTelephone = _blankToNull(telephone);
    final cleanAdresse = _blankToNull(adresse);
    try {
      await _db.transaction(() async {
        final eleveurId = await _db.into(_db.eleveurs).insert(
              EleveursCompanion.insert(
                code: code.trim(),
                nom: cleanNom,
                prenom: Value(cleanPrenom),
                carteFellah: Value(cleanCarteFellah),
                nif: Value(cleanNif),
                article: Value(cleanArticle),
                telephone: Value(cleanTelephone),
                adresse: Value(cleanAdresse),
                rib: Value(cleanRib),
                compteType: Value(cleanRib == null ? null : _blankToNull(compteType)),
              ),
            );

        final existingClientCodes = (await _db.select(_db.clients).get()).map((c) => c.code);
        await _db.into(_db.clients).insert(
              ClientsCompanion.insert(
                code: nextSequentialCode(existingClientCodes, 'CLI-'),
                nom: cleanPrenom == null ? cleanNom : '$cleanNom $cleanPrenom',
                adresse: Value(cleanAdresse),
                carteFellah: Value(cleanCarteFellah),
                nif: Value(cleanNif),
                article: Value(cleanArticle),
                telephone: Value(cleanTelephone),
                isEleveurId: Value(eleveurId),
              ),
            );
      });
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
