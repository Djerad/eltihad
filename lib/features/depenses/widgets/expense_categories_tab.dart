import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/auth_providers.dart';
import '../depenses_providers.dart';
import 'expense_category_form_dialog.dart';

/// Expense categories (ADMIN/GERANT only, like other catalog config).
class ExpenseCategoriesTab extends ConsumerWidget {
  const ExpenseCategoriesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(expenseCategoriesListProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Spacer(),
              if (canEdit)
                FilledButton.icon(
                  onPressed: () => showDialog(context: context, builder: (_) => const ExpenseCategoryFormDialog()),
                  icon: const Icon(Icons.add),
                  label: Text(strings.depensesCategoryNew),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Expanded(
            child: Card(
              child: categoriesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text(strings.errorLabel(error))),
                data: (categories) {
                  if (categories.isEmpty) {
                    return Center(child: Text(strings.depensesNoCategories));
                  }
                  return ListView.separated(
                    itemCount: categories.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return ListTile(
                        title: Text(category.nom),
                        trailing: canEdit
                            ? IconButton(
                                icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                                onPressed: () => _delete(context, ref, strings, category.id, category.nom),
                              )
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AppStrings strings, int id, String nom) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.depensesDeleteCategoryTitle(nom),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(depensesServiceProvider).deleteCategory(actingUser: actingUser, id: id);
      if (context.mounted) showSuccessSnackbar(context, strings.depensesCategoryDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
