import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/pdf/milk_ticket_pdf.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../../settings/settings_providers.dart';
import '../lait_providers.dart';
import '../lait_service.dart';
import '../widgets/milk_payment_mode_dialog.dart';
import '../widgets/milk_statement_form_dialog.dart';

/// Breeder statements: generate (DRAFT), validate (posts the milk credit
/// to the ledger — rule 6's automatic compensation), record the payment,
/// and print the 80mm ticket (CLAUDE.md Phase 4).
class MilkStatementsScreen extends ConsumerWidget {
  const MilkStatementsScreen({super.key});

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);
  static final _qtyFormat = NumberFormat.decimalPattern('fr_FR');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statementsAsync = ref.watch(milkStatementsListProvider);
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Spacer(),
            FilledButton.icon(
              onPressed: () => showDialog(context: context, builder: (_) => const MilkStatementFormDialog()),
              icon: const Icon(Icons.add),
              label: Text(strings.laitNewStatement),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: statementsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (statements) {
                return ResponsiveTable(
                  emptyLabel: strings.laitNoStatement,
                  columns: [
                    ResponsiveColumn(strings.laitColEleveur, flex: 2),
                    ResponsiveColumn(strings.laitColPeriode, flex: 2, hideOnCompact: true),
                    ResponsiveColumn(
                      strings.laitColLitres,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(
                      strings.laitColMontantLait,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(
                      strings.laitColPrimes,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(
                      strings.laitColDeduction,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(strings.laitColNet, flex: 1, alignment: AlignmentDirectional.centerEnd),
                    ResponsiveColumn(strings.laitColStatut, flex: 1),
                    ResponsiveColumn(strings.actions, flex: 2, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [for (final s in statements) _row(context, ref, s, strings)],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _row(BuildContext context, WidgetRef ref, StatementSummary summary, AppStrings strings) {
    final s = summary.statement;
    final isDraft = s.statut == 'DRAFT';
    final isValidated = s.statut == 'VALIDATED';
    final canManage = ref.watch(currentUserProvider)?.role != 'CAISSIER';

    return [
      Text(summary.eleveurNom, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
      Text(
        '${_dateFormat.format(s.periodStart)} - ${_dateFormat.format(s.periodEnd)}',
        overflow: TextOverflow.ellipsis,
      ),
      Text(_qtyFormat.format(s.totalLitres), overflow: TextOverflow.ellipsis),
      Text(_amountFormat.format(s.montantLait), overflow: TextOverflow.ellipsis),
      Text(_amountFormat.format(s.primes), overflow: TextOverflow.ellipsis),
      Text(_amountFormat.format(s.deductionAliments), overflow: TextOverflow.ellipsis),
      Text(
        _amountFormat.format(s.net),
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontWeight: FontWeight.bold, color: s.net < 0 ? Theme.of(context).colorScheme.error : null),
      ),
      _StatusChip(statut: s.statut, strings: strings),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isDraft) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: strings.laitTooltipEditPrimes,
              onPressed: () => showDialog(context: context, builder: (_) => MilkStatementFormDialog(statement: s)),
            ),
            IconButton(
              icon: Icon(Icons.check_circle_outline, size: 20, color: AppTheme.primaryGreen),
              tooltip: strings.laitTooltipValidate,
              onPressed: () => _validate(context, ref, s, strings),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
              tooltip: strings.delete,
              onPressed: () => _delete(context, ref, s, strings),
            ),
          ],
          if (isValidated)
            IconButton(
              icon: const Icon(Icons.payments_outlined, size: 20, color: Colors.orange),
              tooltip: strings.laitTooltipRecordPayment,
              onPressed: () => _recordPayment(context, ref, s, strings),
            ),
          if (!isDraft)
            IconButton(
              icon: const Icon(Icons.print_outlined, size: 20),
              tooltip: strings.laitTooltipPrintTicket,
              onPressed: () => _print(context, ref, s, summary.eleveurNom, strings),
            ),
          // A validated/paid statement already moved real money (ledger
          // credits, maybe a cash payment); deleting it reverses all of
          // that, so it's restricted to ADMIN/GERANT — see
          // LaitService.deleteStatement.
          if (!isDraft && canManage)
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
              tooltip: strings.delete,
              onPressed: () => _delete(context, ref, s, strings),
            ),
        ],
      ),
    ];
  }

  Future<void> _validate(BuildContext context, WidgetRef ref, MilkStatement statement, AppStrings strings) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.laitValidateStatementTitle,
      message: strings.laitValidateStatementMessage,
      confirmLabel: strings.laitTooltipValidate,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(laitServiceProvider).validateStatement(actingUser: actingUser, statementId: statement.id);
      if (context.mounted) showSuccessSnackbar(context, strings.laitStatementValidated);
    } catch (e) {
      final message = e is StateError ? e.message : strings.laitErrorValidating;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, MilkStatement statement, AppStrings strings) async {
    final isDraft = statement.statut == 'DRAFT';
    final confirmed = await confirmDialog(
      context,
      title: isDraft ? strings.laitDeleteDraftTitle : strings.laitDeleteStatementTitle,
      message: isDraft ? strings.deleteConfirmMessage : strings.laitDeleteStatementMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(laitServiceProvider).deleteStatement(actingUser: actingUser, statementId: statement.id);
      if (context.mounted) {
        showSuccessSnackbar(context, isDraft ? strings.laitDraftDeleted : strings.laitStatementDeleted);
      }
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _recordPayment(BuildContext context, WidgetRef ref, MilkStatement statement, AppStrings strings) async {
    String? paymentMode;
    if (statement.net > 0) {
      // A real payment is leaving the coop, so ask how — only "Espèces"
      // posts a cash-register movement (see LaitService.recordPayment).
      paymentMode = await showMilkPaymentModeDialog(
        context,
        message: strings.laitRecordPaymentMessagePositive(_amountFormat.format(statement.net)),
      );
      if (paymentMode == null) return;
    } else {
      final confirmed = await confirmDialog(
        context,
        title: strings.laitRecordPaymentTitle,
        message: strings.laitRecordPaymentMessageZero,
        confirmLabel: strings.confirm,
      );
      if (!confirmed) return;
      paymentMode = 'Espèces';
    }

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(laitServiceProvider).recordPayment(
            actingUser: actingUser,
            statementId: statement.id,
            paymentMode: paymentMode,
          );
      if (context.mounted) showSuccessSnackbar(context, strings.laitPaymentRecorded);
    } catch (e) {
      final message = e is StateError ? e.message : strings.laitErrorRecordingPayment;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _print(
    BuildContext context,
    WidgetRef ref,
    MilkStatement statement,
    String eleveurNom,
    AppStrings strings,
  ) async {
    try {
      final settings = ref.read(settingsMapProvider).valueOrNull ?? {};
      await printMilkTicket(statement: statement, eleveurNom: eleveurNom, coopSettings: settings);
    } catch (_) {
      if (context.mounted) showErrorSnackbar(context, strings.laitErrorPrinting);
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
      case 'PAID':
        color = AppTheme.primaryGreen;
        label = strings.laitStatusPaid;
      case 'VALIDATED':
        color = Colors.orange;
        label = strings.laitStatusValidated;
      default:
        color = Colors.grey;
        label = strings.laitStatusDraft;
    }
    return Chip(
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}
