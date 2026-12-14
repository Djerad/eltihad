import 'package:drift/drift.dart';

import 'users.dart';

/// e.g. Salaires, CNAS, Carburant, Électricité, Loyer, Maintenance...
class ExpenseCategories extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nom => text().unique()();
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();

  DateTimeColumn get date => dateTime()();

  IntColumn get montant => integer()();

  TextColumn get libelle => text().nullable()();

  TextColumn get paymentMode => text().nullable()();

  IntColumn get userId => integer().references(Users, #id)();
}
