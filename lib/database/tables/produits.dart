import 'package:drift/drift.dart';

/// Feed/livestock products sold and bought by the cooperative.
/// `unite`: Qx / Sac 50kg / Kg. Prices are centimes; quantities are real
/// to allow fractional amounts (kg, partial sacks).
/// Current stock is NEVER stored here: it is computed from stock_movements
/// (stock_initial + sum(IN) - sum(OUT)).
class Produits extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get code => text().unique()();

  TextColumn get designation => text()();

  TextColumn get unite => text()();

  IntColumn get prixAchat => integer()();

  IntColumn get prixVente => integer()();

  RealColumn get tvaRate => real()();

  RealColumn get stockInitial => real().withDefault(const Constant(0))();

  RealColumn get stockMin => real().withDefault(const Constant(0))();

  BoolColumn get active => boolean().withDefault(const Constant(true))();
}
