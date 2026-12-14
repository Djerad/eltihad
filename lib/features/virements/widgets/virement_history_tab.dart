import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../auth/auth_providers.dart';
import '../bank_transfer_providers.dart';
import '../bank_transfer_service.dart';
import 'virement_detail_dialog.dart';

final _dateFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
final _periodFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

/// Every previously-generated export, with its status-workflow actions
/// (CLAUDE.md section 7: generated/downloaded/submitted/confirmed/
/// rejected). Generating or downloading a file is never treated as proof
/// of payment here — only [BankTransferService.confirmExport] (ADMIN
/// only) marks the underlying statements paid.
class VirementHistoryTab extends ConsumerWidget {
  const VirementHistoryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final exportsAsync = ref.watch(bankTransferExportsListProvider);
    final role = ref.watch(currentUserProvider)?.role;
    final isAdmin = role == 'ADMIN';
    final isManager = role == 'ADMIN' || role == 'GERANT';

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Card(
        child: exportsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text(strings.errorLabel(error))),
          data: (exports) => ResponsiveTable(
            emptyLabel: strings.virementsNoExport,
            columns: [
              ResponsiveColumn(strings.virementsColReference, flex: 1),
              ResponsiveColumn(strings.virementsPeriod, flex: 2, hideOnCompact: true),
              ResponsiveColumn(strings.virementsColDate, flex: 1, hideOnCompact: true),
              ResponsiveColumn(strings.virementsColCreatedBy, flex: 1, hideOnCompact: true),
              ResponsiveColumn(
                strings.virementsColBeneficiaryCount,
                flex: 1,
                alignment: AlignmentDirectional.centerEnd,
              ),
              ResponsiveColumn(strings.virementsColTotal, flex: 1, alignment: AlignmentDirectional.centerEnd),
              ResponsiveColumn(strings.virementsColStatut, flex: 1),
              ResponsiveColumn(strings.actions, flex: 2, alignment: AlignmentDirectional.centerEnd),
            ],
            rows: [for (final s in exports) _row(context, ref, strings, s, isAdmin: isAdmin, isManager: isManager)],
          ),
        ),
      ),
    );
  }

  List<Widget> _row(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
    BankTransferExportSummary summary, {
    required bool isAdmin,
    required bool isManager,
  }) {
    final export = summary.export;
    return [
      Text(export.reference, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
      Text(
        '${_periodFormat.format(export.periodStart)} - ${_periodFormat.format(export.periodEnd)}',
        overflow: TextOverflow.ellipsis,
      ),
      Text(_dateFormat.format(export.createdAt), overflow: TextOverflow.ellipsis),
      Text(summary.createdByName, overflow: TextOverflow.ellipsis),
      Text('${export.beneficiaryCount}'),
      Text(_amountFormat.format(export.totalAmount / 100), overflow: TextOverflow.ellipsis),
      _StatusChip(statut: export.statut, strings: strings),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.visibility_outlined, size: 20),
            tooltip: strings.virementsTooltipDetail,
            onPressed: () => showDialog(context: context, builder: (_) => VirementDetailDialog(exportId: export.id)),
          ),
          if (isManager && (export.statut == 'GENERATED' || export.statut == 'DOWNLOADED'))
            IconButton(
              icon: const Icon(Icons.send_outlined, size: 20, color: Colors.blueGrey),
              tooltip: strings.virementsTooltipSubmit,
              onPressed: () => _submit(context, ref, strings, export.id),
            ),
          if (isAdmin && export.statut == 'SUBMITTED') ...[
            IconButton(
              icon: Icon(Icons.verified_outlined, size: 20, color: AppTheme.primaryGreen),
              tooltip: strings.virementsTooltipConfirm,
              onPressed: () => _confirm(context, ref, strings, export.id),
            ),
            IconButton(
              icon: Icon(Icons.cancel_outlined, size: 20, color: Theme.of(context).colorScheme.error),
              tooltip: strings.virementsTooltipReject,
              onPressed: () => _reject(context, ref, strings, export.id),
            ),
          ],
        ],
      ),
    ];
  }

  Future<void> _submit(BuildContext context, WidgetRef ref, AppStrings strings, int exportId) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.virementsSubmitTitle,
      message: strings.virementsSubmitMessage,
      confirmLabel: strings.confirm,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(bankTransferServiceProvider).markSubmitted(actingUser: actingUser, exportId: exportId);
      if (context.mounted) showSuccessSnackbar(context, strings.virementsSubmitted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.genericError;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref, AppStrings strings, int exportId) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.virementsConfirmPaymentTitle,
      message: strings.virementsConfirmPaymentMessage,
      confirmLabel: strings.confirm,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(bankTransferServiceProvider).confirmExport(actingUser: actingUser, exportId: exportId);
      if (context.mounted) showSuccessSnackbar(context, strings.virementsPaymentConfirmed);
    } catch (e) {
      final message = e is StateError ? e.message : strings.virementsErrorConfirming;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref, AppStrings strings, int exportId) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.virementsRejectTitle,
      message: strings.virementsRejectMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(bankTransferServiceProvider).rejectExport(actingUser: actingUser, exportId: exportId);
      if (context.mounted) showSuccessSnackbar(context, strings.virementsRejected);
    } catch (e) {
      final message = e is StateError ? e.message : strings.genericError;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.statut, required this.strings});

  final String statut;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;
    switch (statut) {
      case 'CONFIRMED':
        color = AppTheme.primaryGreen;
        label = strings.virementsStatusConfirmed;
      case 'REJECTED':
        color = Theme.of(context).colorScheme.error;
        label = strings.virementsStatusRejected;
      case 'SUBMITTED':
        color = Colors.blueGrey;
        label = strings.virementsStatusSubmitted;
      case 'DOWNLOADED':
        color = Colors.orange;
        label = strings.virementsStatusDownloaded;
      default:
        color = Colors.grey;
        label = strings.virementsStatusGenerated;
    }
    return Chip(
      label: Text(label, overflow: TextOverflow.ellipsis),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}
