import 'package:drift/drift.dart';

import 'users.dart';

/// Cash register movements (in/out). The balance is always computed by
/// summing these rows, never stored as a running total.
class CashMovements extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get date => dateTime()();

  /// IN / OUT
  TextColumn get type => text()();

  IntColumn get montant => integer()();

  /// e.g. VENTE / EXPENSE / MILK_PAYMENT / MANUAL
  TextColumn get sourceType => text().nullable()();

  IntColumn get sourceId => integer().nullable()();

  TextColumn get libelle => text().nullable()();

  IntColumn get userId => integer().references(Users, #id)();
}
