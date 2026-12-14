import 'package:drift/drift.dart';

import 'eleveurs.dart';

/// Clients who buy feed/livestock products. A client may also be a breeder
/// (is_eleveur_id), in which case the two ledgers can be reconciled.
class Clients extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get code => text().unique()();

  TextColumn get nom => text()();

  TextColumn get adresse => text().nullable()();

  TextColumn get carteFellah => text().nullable()();

  TextColumn get nif => text().nullable()();

  TextColumn get nis => text().nullable()();

  TextColumn get article => text().nullable()();

  TextColumn get activite => text().nullable()();

  TextColumn get telephone => text().nullable()();

  IntColumn get isEleveurId =>
      integer().nullable().references(Eleveurs, #id)();
}
