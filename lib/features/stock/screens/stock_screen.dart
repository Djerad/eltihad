import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../../core/widgets/search_field.dart';
import '../../auth/auth_providers.dart';
import '../stock_providers.dart';
import '../stock_service.dart';
import '../widgets/stock_adjustment_dialog.dart';
import '../widgets/stock_history_dialog.dart';

class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stockAsync = ref.watch(stockStateListProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchField(
          controller: _searchController,
          hintText: strings.stockSearchHint,
          onChanged: (value) => setState(() => _query = value.toLowerCase()),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: stockAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (states) {
                final filtered = _query.isEmpty
                    ? states
                    : states
                        .where((s) =>
                            s.produit.designation.toLowerCase().contains(_query) ||
                            s.produit.code.toLowerCase().contains(_query))
                        .toList();

                return ResponsiveTable(
                  emptyLabel: strings.stockEmpty,
                  columns: [
                    ResponsiveColumn(strings.stockColCode, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.stockColDesignation, flex: 2),
                    ResponsiveColumn(strings.stockColUnite, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(
                      strings.stockColCurrent,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                    ResponsiveColumn(
                      strings.stockColMin,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(strings.stockColAlert, flex: 1),
                    ResponsiveColumn(strings.actions, flex: 1, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [for (final s in filtered) _row(context, strings, s, canEdit)],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _row(BuildContext context, AppStrings strings, StockState state, bool canEdit) {
    final produit = state.produit;
    return [
      Text(produit.code, overflow: TextOverflow.ellipsis),
      Text(
        produit.designation,
        style: const TextStyle(fontWeight: FontWeight.w700),
        overflow: TextOverflow.ellipsis,
      ),
      Text(strings.stockUniteLabel(produit.unite), overflow: TextOverflow.ellipsis),
      Text(
        _formatQuantite(state.current),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: state.isBelowMin ? Theme.of(context).colorScheme.error : null,
        ),
      ),
      Text(_formatQuantite(produit.stockMin)),
      state.isBelowMin
          ? Chip(
              label: Text(strings.stockLowStock),
              backgroundColor: Theme.of(context).colorScheme.error.withValues(alpha: 0.12),
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.error),
              visualDensity: VisualDensity.compact,
            )
          : const SizedBox.shrink(),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.history, size: 20),
            tooltip: strings.stockTooltipHistory,
            onPressed: () => showDialog(context: context, builder: (_) => StockHistoryDialog(produit: produit)),
          ),
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.tune, size: 20),
              tooltip: strings.stockTooltipAdjustment,
              onPressed: () => showDialog(
                context: context,
                builder: (_) => StockAdjustmentDialog(produit: produit, currentStock: state.current),
              ),
            ),
        ],
      ),
    ];
  }

  String _formatQuantite(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(2);
}
