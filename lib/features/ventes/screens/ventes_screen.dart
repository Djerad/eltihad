import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/pdf/invoice_pdf.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../database/app_database.dart';
import '../../../database/database_providers.dart';
import '../../auth/auth_providers.dart';
import '../../settings/settings_providers.dart';
import '../ventes_providers.dart';
import '../ventes_service.dart';
import '../widgets/vente_form_dialog.dart';

class VentesScreen extends ConsumerWidget {
  const VentesScreen({super.key});

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ventesAsync = ref.watch(ventesListProvider);
    final canManage = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Spacer(),
            FilledButton.icon(
              onPressed: () => showDialog(context: context, builder: (_) => const VenteFormDialog()),
              icon: const Icon(Icons.add),
              label: Text(strings.ventesNewSaleButton),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: ventesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (ventes) {
                if (ventes.isEmpty) {
                  return Center(child: Text(strings.ventesNoSales));
                }
                return SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(strings.ventesColType)),
                          DataColumn(label: Text(strings.ventesColNumero)),
                          DataColumn(label: Text(strings.ventesColDate)),
                          DataColumn(label: Text(strings.ventesColClient)),
                          DataColumn(label: Text(strings.ventesColPaiement)),
                          DataColumn(label: Text(strings.ventesColTotalTtc), numeric: true),
                          DataColumn(label: Text(strings.ventesColStatut)),
                          const DataColumn(label: Text('')),
                        ],
                        rows: [for (final v in ventes) _row(context, ref, strings, v, ventes, canManage)],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  DataRow _row(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
    VenteSummary vente,
    List<VenteSummary> all,
    bool canManage,
  ) {
    final doc = vente.document;
    final isDraft = doc.statut == 'DRAFT';
    final isFacture = doc.type == 'FACTURE';

    String? cancelledReference;
    if (doc.type == 'AVOIR' && doc.avoirOfId != null) {
      final original = all.where((v) => v.document.id == doc.avoirOfId).firstOrNull;
      if (original != null) cancelledReference = '${original.document.numero}/${original.document.annee}';
    }

    return DataRow(
      cells: [
        DataCell(Text(_typeLabel(strings, doc.type))),
        DataCell(Text(doc.numero == null ? strings.ventesStatusDraft : '${doc.numero}/${doc.annee}')),
        DataCell(Text(_dateFormat.format(doc.date))),
        DataCell(Text(vente.clientNom)),
        DataCell(Text(strings.ventesPaymentModeLabel(doc.paymentMode))),
        DataCell(Text(_amountFormat.format(doc.totalTtc / 100))),
        DataCell(_StatusCell(document: doc, cancelledReference: cancelledReference)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.visibility_outlined, size: 20),
                tooltip: isDraft ? strings.edit : strings.ventesView,
                onPressed: () => _openForm(context, ref, doc),
              ),
              if (isDraft) ...[
                IconButton(
                  icon: Icon(Icons.check_circle_outline, size: 20, color: AppTheme.primaryGreen),
                  tooltip: strings.ventesValidateAction,
                  onPressed: () => _validate(context, ref, strings, doc),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                  tooltip: strings.delete,
                  onPressed: () => _delete(context, ref, strings, doc),
                ),
              ],
              if (!isDraft)
                IconButton(
                  icon: const Icon(Icons.print_outlined, size: 20),
                  tooltip: strings.ventesPrintAction,
                  onPressed: () => _print(context, ref, strings, doc, all),
                ),
              if (isFacture && !isDraft && canManage)
                _AvoirButton(factureId: doc.id, onPressed: () => _createAvoir(context, ref, strings, doc)),
            ],
          ),
        ),
      ],
    );
  }

  String _typeLabel(AppStrings strings, String type) {
    switch (type) {
      case 'FACTURE':
        return strings.ventesTypeFacture;
      case 'BL':
        return strings.ventesTypeBl;
      case 'AVOIR':
        return strings.ventesTypeAvoir;
      default:
        return type;
    }
  }

  Future<void> _openForm(BuildContext context, WidgetRef ref, Document document) async {
    final lines = await ref.read(ventesServiceProvider).watchLines(document.id).first;
    if (!context.mounted) return;
    showDialog(context: context, builder: (_) => VenteFormDialog(document: document, initialLines: lines));
  }

  Future<void> _validate(BuildContext context, WidgetRef ref, AppStrings strings, Document document) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.ventesValidateTitle,
      message: strings.ventesValidateMessage,
      confirmLabel: strings.ventesValidateAction,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(ventesServiceProvider).validate(actingUser: actingUser, documentId: document.id);
      if (context.mounted) showSuccessSnackbar(context, strings.ventesSaleValidated);
    } catch (e) {
      final message = e is StateError ? e.message : strings.ventesErrorValidating;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AppStrings strings, Document document) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.ventesDeleteDraftTitle,
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(ventesServiceProvider).deleteDraft(actingUser: actingUser, documentId: document.id);
      if (context.mounted) showSuccessSnackbar(context, strings.ventesDraftDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _createAvoir(BuildContext context, WidgetRef ref, AppStrings strings, Document document) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.ventesCreateAvoirTitle,
      message: strings.ventesCreateAvoirMessage,
      confirmLabel: strings.ventesCreateAvoirConfirmLabel,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(ventesServiceProvider).createAvoir(actingUser: actingUser, factureId: document.id);
      if (context.mounted) showSuccessSnackbar(context, strings.ventesAvoirCreated);
    } catch (e) {
      final message = e is StateError ? e.message : strings.ventesErrorCreatingAvoir;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _print(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
    Document document,
    List<VenteSummary> all,
  ) async {
    try {
      final db = ref.read(databaseProvider);
      final client = await (db.select(db.clients)..where((c) => c.id.equals(document.tiersId))).getSingle();
      final lines = await ref.read(ventesServiceProvider).watchLines(document.id).first;
      final settings = ref.read(settingsMapProvider).valueOrNull ?? {};

      String? cancelledReference;
      if (document.type == 'AVOIR' && document.avoirOfId != null) {
        final original = all.where((v) => v.document.id == document.avoirOfId).firstOrNull;
        if (original != null) {
          cancelledReference = '${original.document.numero}/${original.document.annee}';
        }
      }

      await printDocument(
        document: document,
        lines: lines,
        client: client,
        coopSettings: settings,
        cancelledReference: cancelledReference,
      );
    } catch (e) {
      if (context.mounted) showErrorSnackbar(context, strings.ventesErrorPrinting);
    }
  }
}

class _StatusCell extends ConsumerWidget {
  const _StatusCell({required this.document, required this.cancelledReference});

  final Document document;
  final String? cancelledReference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    if (document.type == 'AVOIR') {
      return Chip(
        label: Text(
          cancelledReference == null ? strings.ventesTypeAvoir : strings.ventesAvoirCancelsFacture(cancelledReference!),
        ),
        backgroundColor: Colors.orange.withValues(alpha: 0.12),
        labelStyle: const TextStyle(color: Colors.orange),
        visualDensity: VisualDensity.compact,
      );
    }
    final isValidated = document.statut == 'VALIDATED';
    final color = isValidated ? AppTheme.primaryGreen : Colors.grey;
    return Chip(
      label: Text(isValidated ? strings.ventesStatusValidated : strings.ventesStatusDraft),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}

/// Shows the Avoir action, or an "Annulée" badge once one already exists —
/// a validated Facture is never edited, so this is the only way to know.
class _AvoirButton extends ConsumerWidget {
  const _AvoirButton({required this.factureId, required this.onPressed});

  final int factureId;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avoirAsync = ref.watch(venteAvoirProvider(factureId));
    final avoir = avoirAsync.valueOrNull;
    final strings = ref.watch(appStringsProvider);
    if (avoir != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Tooltip(
          message: strings.ventesAlreadyCancelledByAvoir,
          child: const Icon(Icons.block, size: 18, color: Colors.grey),
        ),
      );
    }
    return IconButton(
      icon: const Icon(Icons.undo, size: 20, color: Colors.orange),
      tooltip: strings.ventesCreateAvoirTooltip,
      onPressed: onPressed,
    );
  }
}
