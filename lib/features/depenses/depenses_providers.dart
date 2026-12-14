import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'depenses_service.dart';

final depensesServiceProvider =
    Provider<DepensesService>((ref) => DepensesService(ref.watch(databaseProvider)));

final expenseCategoriesListProvider =
    StreamProvider<List<ExpenseCategory>>((ref) => ref.watch(depensesServiceProvider).watchCategories());

final expensesListProvider =
    StreamProvider<List<ExpenseSummary>>((ref) => ref.watch(depensesServiceProvider).watchAll());
