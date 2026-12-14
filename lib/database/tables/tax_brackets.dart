import 'package:drift/drift.dart';

/// Configurable tax rates. Never hard-code TVA or Droit de timbre rates.
/// `type`: 'TVA' or 'TIMBRE'. `rate` is a fraction (0.19 = 19%).
/// Amount bounds are in centimes; `maxAmount` null means open-ended bracket.
class TaxBrackets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get type => text()();

  IntColumn get minAmount => integer()();

  IntColumn get maxAmount => integer().nullable()();

  RealColumn get rate => real()();
}
