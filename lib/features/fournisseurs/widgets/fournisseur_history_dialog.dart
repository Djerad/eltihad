import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../database/app_database.dart';
import '../fournisseurs_providers.dart';

/// Lists every ledger movement (debit/credit) for one supplier, newest
/// first. Mirrors `ClientHistoryDialog`; debit here means a credit
/// purchase (we now owe more), credit means a payment we made.
class FournisseurHistoryDialog extends ConsumerWidget {
  const FournisseurHistoryDialog({super.key, required this.fournisseur});

  final Fournisseur fournisseur;

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movementsAsync = ref.watch(fournisseurMovementsProvider(fournisseur.id));
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(strings.fournisseursHistoryTitle(fournisseur.nom)),
      content: SizedBox(
        width: 560,
        height: 420,
        child: movementsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text(strings.errorLabel(error))),
          data: (movements) {
            if (movements.isEmpty) {
              return Center(child: Text(strings.fournisseursNoMovements));
            }
            return ListView.separated(
              itemCount: movements.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final m = movements[index];
                final isDebit = m.debit > 0;
                final amount = isDebit ? m.debit : m.credit;
                final color = isDebit ? Theme.of(context).colorScheme.error : AppTheme.primaryGreen;
                return ListTile(
                  dense: true,
                  leading: SizedBox(
                    width: 64,
                    child: Text(
                      isDebit ? strings.fournisseursDebitLabel : strings.fournisseursCreditLabel,
                      style: TextStyle(color: color, fontWeight: FontWeight.w600),
                    ),
                  ),
                  title: Text(_amountFormat.format(amount)),
                  subtitle: Text(m.libelle ?? ''),
                  trailing: Text(_dateFormat.format(m.date)),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.fournisseursCloseLabel)),
      ],
    );
  }
}
