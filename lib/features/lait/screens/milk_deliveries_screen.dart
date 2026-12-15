import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/pdf/milk_delivery_pdf.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../../settings/settings_providers.dart';
import '../laiteries_providers.dart';
import '../lait_providers.dart';
import '../widgets/milk_delivery_form_dialog.dart';

/// Deliveries to dairies, plus the collected-vs-delivered gap for the
/// current month (CLAUDE.md Phase 4). Open to every role, like the rest
/// of the Lait module — "milk" is explicit CAISSIER data-entry scope.
class MilkDeliveriesScreen extends ConsumerWidget {
  const MilkDeliveriesScreen({super.key});

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);
  static final _qtyFormat = NumberFormat.decimalPattern('fr_FR');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final period = (start: DateTime(now.year, now.month, 1), end: DateTime(now.year, now.month + 1, 0));
    final gapAsync = ref.watch(milkGapProvider(period));
    final deliveriesAsync = ref.watch(milkDeliveriesListProvider);
    final laiteriesAsync = ref.watch(laiteriesListProvider);
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppTheme.spaceMd,
          runSpacing: AppTheme.spaceSm,
          children: [
            _GapCard(
              monthLabel: DateFormat('MMMM yyyy', 'fr_FR').format(now),
              gapAsync: gapAsync,
              qtyFormat: _qtyFormat,
              strings: strings,
            ),
            IconButton(
              icon: const Icon(Icons.refresh, size: 20),
              tooltip: strings.laitRefresh,
              onPressed: () => ref.invalidate(milkGapProvider(period)),
            ),
            FilledButton.icon(
              onPressed: () => showDialog(context: context, builder: (_) => const MilkDeliveryFormDialog()),
              icon: const Icon(Icons.add),
              label: Text(strings.laitNewDelivery),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: deliveriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (deliveries) {
                final laiteriesById = {for (final l in laiteriesAsync.valueOrNull ?? []) l.id: l};
                return ResponsiveTable(
                  emptyLabel: strings.laitNoDelivery,
                  columns: [
                    ResponsiveColumn(strings.laitColDate, flex: 1),
                    ResponsiveColumn(strings.laitColLaiterie, flex: 2),
                    ResponsiveColumn(strings.laitColLitres, flex: 1, alignment: AlignmentDirectional.centerEnd),
                    ResponsiveColumn(
                      strings.laitColPrixUnitaire,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(strings.laitColNote, flex: 2, hideOnCompact: true),
                    ResponsiveColumn(strings.actions, flex: 1, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [
                    for (final d in deliveries) _row(context, ref, d, laiteriesById[d.laiterieId], strings),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _row(
    BuildContext context,
    WidgetRef ref,
    MilkDelivery delivery,
    Laiterie? laiterie,
    AppStrings strings,
  ) {
    return [
      Text(_dateFormat.format(delivery.date), overflow: TextOverflow.ellipsis),
      Text(laiterie?.nom ?? '-', style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
      Text(_qtyFormat.format(delivery.litres), overflow: TextOverflow.ellipsis),
      Text(_amountFormat.format(delivery.prixUnitaire), overflow: TextOverflow.ellipsis),
      Text(delivery.note ?? '', overflow: TextOverflow.ellipsis),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.print_outlined, size: 20),
            tooltip: strings.laitTooltipPrintDeliveryInvoice,
            onPressed: laiterie == null ? null : () => _print(context, ref, delivery, laiterie, strings),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: strings.edit,
            onPressed: () => showDialog(context: context, builder: (_) => MilkDeliveryFormDialog(delivery: delivery)),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
            tooltip: strings.delete,
            onPressed: () => _delete(context, ref, delivery, strings),
          ),
        ],
      ),
    ];
  }

  Future<void> _print(
    BuildContext context,
    WidgetRef ref,
    MilkDelivery delivery,
    Laiterie laiterie,
    AppStrings strings,
  ) async {
    try {
      final settings = ref.read(settingsMapProvider).valueOrNull ?? {};
      await printMilkDeliveryDocument(delivery: delivery, laiterie: laiterie, coopSettings: settings);
    } catch (_) {
      if (context.mounted) showErrorSnackbar(context, strings.laitErrorPrinting);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, MilkDelivery delivery, AppStrings strings) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.laitDeleteDeliveryTitle,
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(laitServiceProvider).deleteDelivery(actingUser: actingUser, id: delivery.id);
      if (context.mounted) showSuccessSnackbar(context, strings.laitDeliveryDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}

class _GapCard extends StatelessWidget {
  const _GapCard({required this.monthLabel, required this.gapAsync, required this.qtyFormat, required this.strings});

  final String monthLabel;
  final AsyncValue<double> gapAsync;
  final NumberFormat qtyFormat;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final gap = gapAsync.valueOrNull;
    final balanced = gap != null && gap.abs() < 0.01;
    final color = gap == null ? Colors.grey : (balanced ? AppTheme.primaryGreen : Theme.of(context).colorScheme.error);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
              child: Icon(
                balanced ? Icons.check_circle_rounded : Icons.swap_vert_rounded,
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.laitGapLabel(monthLabel),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                ),
                Text(
                  gap == null ? '…' : '${qtyFormat.format(gap)} L',
                  style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
