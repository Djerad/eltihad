import 'package:drift/drift.dart';

/// One ledger per third party (debit/credit). A breeder taking feed on
/// credit = debit; milk delivered = credit. The net of these rows is the
/// automatic compensation (المقاصة) shown on the milk payment statement.
/// `tiersType`: ELEVEUR / CLIENT / FOURNISSEUR.
class TiersMovements extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get tiersType => text()();

  IntColumn get tiersId => integer()();

  DateTimeColumn get date => dateTime()();

  IntColumn get debit => integer().withDefault(const Constant(0))();

  IntColumn get credit => integer().withDefault(const Constant(0))();

  /// e.g. VENTE / ACHAT / MILK_STATEMENT / PAIEMENT
  TextColumn get sourceType => text().nullable()();

  IntColumn get sourceId => integer().nullable()();

  TextColumn get libelle => text().nullable()();
}
