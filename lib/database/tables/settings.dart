import 'package:drift/drift.dart';

/// Generic key/value store for cooperative settings (name, address, NIF,
/// NIS, N° Article, RIB CPA, phone, logo path, backup folder, etc.).
/// Never hard-code these values in the app.
class Settings extends Table {
  TextColumn get key => text()();

  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}
