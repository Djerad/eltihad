import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/expense_categories_tab.dart';
import '../widgets/expenses_tab.dart';

/// Expenses (CAISSIER data-entry scope per CLAUDE.md roles) and their
/// categories (ADMIN/GERANT config).
class DepensesScreen extends ConsumerWidget {
  const DepensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              labelColor: AppTheme.primaryGreen,
              indicatorColor: AppTheme.primaryGreen,
              tabs: [
                Tab(text: strings.depensesTabExpenses),
                Tab(text: strings.depensesTabCategories),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(children: [ExpensesTab(), ExpenseCategoriesTab()]),
          ),
        ],
      ),
    );
  }
}
