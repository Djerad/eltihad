import 'package:drift/drift.dart';

import 'users.dart';

/// Every sensitive action (validate, cancel, delete, login, backup) is
/// written here (see CLAUDE.md rule 8). `userId` is nullable to still log
/// failed login attempts where the user could not be identified.
class AuditLog extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get userId => integer().nullable().references(Users, #id)();

  TextColumn get action => text()();

  TextColumn get entity => text().nullable()();

  IntColumn get entityId => integer().nullable()();

  TextColumn get details => text().nullable()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}
