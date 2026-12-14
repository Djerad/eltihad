import 'package:drift/drift.dart';

import 'produits.dart';
import 'users.dart';

/// Sales/purchase documents: FACTURE, BL (bon de livraison), AVOIR (credit
/// note), BON_ENTREE (supplier receipt).
/// Validated documents are never edited or deleted (see CLAUDE.md rule 2);
/// numero/annee are assigned only at validation via `numbering`.
/// All money columns are centimes.
class Documents extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// FACTURE / BL / AVOIR / BON_ENTREE
  TextColumn get type => text()();

  /// Sequential number within (type, annee). Null until validated.
  IntColumn get numero => integer().nullable()();

  IntColumn get annee => integer()();

  DateTimeColumn get date => dateTime()();

  /// ELEVEUR / CLIENT / FOURNISSEUR / LAITERIE
  TextColumn get tiersType => text()();

  IntColumn get tiersId => integer()();

  /// DRAFT / VALIDATED / CANCELLED
  TextColumn get statut => text().withDefault(const Constant('DRAFT'))();

  /// Espèces / Chèque / Virement / Crédit
  TextColumn get paymentMode => text().nullable()();

  IntColumn get totalHt => integer().withDefault(const Constant(0))();

  IntColumn get totalTva => integer().withDefault(const Constant(0))();

  IntColumn get timbre => integer().withDefault(const Constant(0))();

  IntColumn get totalTtc => integer().withDefault(const Constant(0))();

  TextColumn get vehiculeMatricule => text().nullable()();

  TextColumn get chauffeur => text().nullable()();

  /// Set on an AVOIR: the FACTURE it cancels.
  IntColumn get avoirOfId => integer().nullable().references(Documents, #id)();

  IntColumn get createdBy => integer().references(Users, #id)();
}

/// Lines of a document. Designation/price/tva are copied at validation so
/// historical documents never change if the product is edited later
/// (see CLAUDE.md rule 4).
class DocumentLines extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get documentId => integer().references(Documents, #id)();

  IntColumn get produitId => integer().references(Produits, #id)();

  TextColumn get designation => text()();

  RealColumn get quantite => real()();

  IntColumn get prixUnitaire => integer()();

  RealColumn get tvaRate => real()();

  IntColumn get totalHt => integer()();
}

/// Last assigned sequential number per document type and year. Numbers are
/// granted only inside a DB transaction, at validation, to guarantee no
/// gaps (see CLAUDE.md rule 3).
class Numbering extends Table {
  TextColumn get docType => text()();

  IntColumn get annee => integer()();

  IntColumn get lastNumber => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {docType, annee};
}
