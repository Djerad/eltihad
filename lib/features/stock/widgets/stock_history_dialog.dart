import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../database/app_database.dart';
import '../stock_providers.dart';

/// Lists every stock movement (IN/OUT/ADJUST) for one product, newest first.
class StockHistoryDialog extends ConsumerWidget {
  const StockHistoryDialog({super.key, required this.produit});

  final Produit produit;

  static final _dateFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movementsAsync = ref.watch(stockMovementsProvider(produit.id));
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(strings.stockHistoryTitle(produit.designation)),
      content: SizedBox(
        width: 560,
        height: 420,
        child: movementsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text(strings.errorLabel(error))),
          data: (movements) {
            if (movements.isEmpty) {
              return Center(child: Text(strings.stockNoMovements));
            }
            return ListView.separated(
              itemCount: movements.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final m = movements[index];
                final sign = m.type == 'OUT' ? '-' : '+';
                final color = m.type == 'OUT'
                    ? Theme.of(context).colorScheme.error
                    : AppTheme.primaryGreen;
                return ListTile(
                  dense: true,
                  leading: SizedBox(
                    width: 64,
                    child: Text(_labelFor(strings, m.type), style: TextStyle(color: color, fontWeight: FontWeight.w600)),
                  ),
                  title: Text('$sign${m.quantite} ${strings.stockUniteLabel(produit.unite)}'),
                  subtitle: Text(m.note ?? ''),
                  trailing: Text(_dateFormat.format(m.date)),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.stockClose)),
      ],
    );
  }

  String _labelFor(AppStrings strings, String type) {
    switch (type) {
      case 'IN':
        return strings.stockMovementIn;
      case 'OUT':
        return strings.stockMovementOut;
      default:
        return strings.stockMovementAdjust;
    }
  }
}
