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
import '../settings_providers.dart';
import 'tax_bracket_form_dialog.dart';

/// TVA and Droit de timbre brackets, configurable instead of hard-coded
/// (see CLAUDE.md rule 5).
class TauxTab extends ConsumerWidget {
  const TauxTab({super.key});

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bracketsAsync = ref.watch(taxBracketsProvider);
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => showDialog(context: context, builder: (_) => const TaxBracketFormDialog()),
              icon: const Icon(Icons.add),
              label: Text(strings.settingsNewRate),
            ),
          ),
        ),
        Expanded(
          child: bracketsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text(strings.errorLabel(error))),
            data: (brackets) {
              if (brackets.isEmpty) {
                return Center(child: Text(strings.settingsNoRates));
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(strings.settingsColType)),
                    DataColumn(label: Text(strings.settingsColMin), numeric: true),
                    DataColumn(label: Text(strings.settingsColMax), numeric: true),
                    DataColumn(label: Text(strings.settingsColRate), numeric: true),
                    const DataColumn(label: Text('')),
                  ],
                  rows: [for (final bracket in brackets) _row(context, ref, strings, bracket)],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  DataRow _row(BuildContext context, WidgetRef ref, AppStrings strings, TaxBracket bracket) {
    return DataRow(
      cells: [
        DataCell(Text(bracket.type == 'TVA' ? strings.settingsTypeTva : strings.settingsTypeTimbre)),
        DataCell(Text(_amountFormat.format(bracket.minAmount / 100))),
        DataCell(Text(
          bracket.maxAmount == null ? strings.settingsUnlimited : _amountFormat.format(bracket.maxAmount! / 100),
        )),
        DataCell(Text('${(bracket.rate * 100).toStringAsFixed(2)} %')),
        DataCell(Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => showDialog(context: context, builder: (_) => TaxBracketFormDialog(bracket: bracket)),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
              onPressed: () => _delete(context, ref, strings, bracket),
            ),
          ],
        )),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AppStrings strings, TaxBracket bracket) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.settingsDeleteRateTitle,
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(settingsServiceProvider).deleteTaxBracket(bracket.id, actingUser: actingUser);
      if (context.mounted) showSuccessSnackbar(context, strings.settingsRateDeleted);
    } catch (_) {
      if (context.mounted) showErrorSnackbar(context, strings.errorDeleting);
    }
  }
}
