import 'package:drift/drift.dart';

/// Breeders (éleveurs) who deliver milk and may also buy feed on credit.
class Eleveurs extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get code => text().unique()();

  TextColumn get nom => text()();

  TextColumn get prenom => text().nullable()();

  TextColumn get carteFellah => text().nullable()();

  TextColumn get nif => text().nullable()();

  TextColumn get article => text().nullable()();

  TextColumn get telephone => text().nullable()();

  TextColumn get adresse => text().nullable()();

  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Bank/postal account for CPA bank transfer payments (added in schema
  /// v2). Exactly 20 numeric digits when present — see
  /// `core/calculations/rib.dart`. Stored as text, never as an int, so
  /// leading zeros are preserved. Nullable: existing breeders are not
  /// required to have one, and it only becomes mandatory at the point
  /// they're selected for a bank transfer export.
  TextColumn get rib => text().nullable()();

  /// 'CCP' or 'CPA' (bank vs. postal account) — null means not yet set,
  /// same as [rib]. A free column rather than an enum type: Drift has no
  /// native enum column and the exporter only ever reads it as text.
  TextColumn get compteType => text().nullable()();
}
