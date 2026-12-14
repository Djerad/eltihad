import 'package:drift/drift.dart';

import 'documents.dart';
import 'produits.dart';

/// Every stock change. Current stock is always computed by summing these
/// rows (stock_initial + IN - OUT, ADJUST can be either direction) —
/// never stored as a plain number on the product.
class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get produitId => integer().references(Produits, #id)();

  /// IN / OUT / ADJUST
  TextColumn get type => text()();

  RealColumn get quantite => real()();

  DateTimeColumn get date => dateTime()();

  /// Link to the document (sale, purchase...) that caused this movement,
  /// if any.
  IntColumn get documentId =>
      integer().nullable().references(Documents, #id)();

  TextColumn get note => text().nullable()();
}
