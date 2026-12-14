import 'package:drift/drift.dart';

/// Dairies the cooperative delivers collected milk to.
/// `@DataClassName` is needed because Drift's default singularization
/// assumes English "-ies -> -y" (would produce "Laitery" otherwise).
@DataClassName('Laiterie')
class Laiteries extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nom => text()();

  TextColumn get adresse => text().nullable()();

  TextColumn get telephone => text().nullable()();
}
