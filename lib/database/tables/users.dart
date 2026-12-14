import 'package:drift/drift.dart';

/// Application users. Roles are plain strings checked in services:
/// ADMIN, GERANT, CAISSIER (see CLAUDE.md "Roles").
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get username => text().unique()();

  TextColumn get passwordHash => text()();

  TextColumn get fullName => text()();

  /// ADMIN / GERANT / CAISSIER
  TextColumn get role => text()();

  BoolColumn get active => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}
