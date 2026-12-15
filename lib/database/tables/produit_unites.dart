import 'package:drift/drift.dart';

/// Configurable list of product units (e.g. Qx, Sac 50kg, Kg) shown in the
/// product form's unit dropdown. A simple named list, same shape as
/// `ExpenseCategories` — `produits.unite` stores the chosen name as free
/// text, not a foreign key, so removing a unité here only affects what's
/// offered for new products.
class ProduitUnites extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nom => text().unique()();
}
