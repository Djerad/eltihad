import 'package:drift/drift.dart';

/// Suppliers the cooperative buys feed/livestock products from.
class Fournisseurs extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nom => text()();

  TextColumn get adresse => text().nullable()();

  TextColumn get nif => text().nullable()();

  TextColumn get nis => text().nullable()();

  TextColumn get article => text().nullable()();

  TextColumn get rc => text().nullable()();

  TextColumn get telephone => text().nullable()();
}
