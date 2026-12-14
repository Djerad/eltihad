import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../depenses_providers.dart';
import '../depenses_service.dart';
import 'expense_form_dialog.dart';

class ExpensesTab extends ConsumerWidget {
  const ExpensesTab({super.key});

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesListProvider);
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Spacer(),
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const ExpenseFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.depensesExpenseNew),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Expanded(
            child: Card(
              child: expensesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text(strings.errorLabel(error))),
                data: (expenses) {
                  if (expenses.isEmpty) {
                    return Center(child: Text(strings.depensesNoExpenses));
                  }
                  return SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text(strings.depensesColDate)),
                            DataColumn(label: Text(strings.depensesColCategory)),
                            DataColumn(label: Text(strings.depensesColAmount), numeric: true),
                            DataColumn(label: Text(strings.depensesColPaymentMode)),
                            DataColumn(label: Text(strings.depensesColLabel)),
                            const DataColumn(label: Text('')),
                          ],
                          rows: [for (final e in expenses) _row(context, ref, strings, e)],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  DataRow _row(BuildContext context, WidgetRef ref, AppStrings strings, ExpenseSummary summary) {
    final expense = summary.expense;
    return DataRow(
      cells: [
        DataCell(Text(_dateFormat.format(expense.date))),
        DataCell(Text(summary.categoryNom)),
        DataCell(Text(_amountFormat.format(expense.montant / 100))),
        DataCell(Text(strings.depensesPaymentModeLabel(expense.paymentMode))),
        DataCell(Text(expense.libelle ?? '', overflow: TextOverflow.ellipsis)),
        DataCell(
          IconButton(
            icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
            onPressed: () => _delete(context, ref, strings, expense),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AppStrings strings, Expense expense) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.depensesDeleteExpenseTitle,
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(depensesServiceProvider).delete(actingUser: actingUser, id: expense.id);
      if (context.mounted) showSuccessSnackbar(context, strings.depensesExpenseDeleted);
    } catch (_) {
      if (context.mounted) showErrorSnackbar(context, strings.errorDeleting);
    }
  }
}
