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
import '../achats_providers.dart';
import '../achats_service.dart';
import '../widgets/achat_form_dialog.dart';

class AchatsScreen extends ConsumerWidget {
  const AchatsScreen({super.key});

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achatsAsync = ref.watch(achatsListProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Spacer(),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const AchatFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.achatsNewEntryButton),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: achatsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (achats) {
                if (achats.isEmpty) {
                  return Center(child: Text(strings.achatsNoEntries));
                }
                return SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(strings.achatsColNumero)),
                          DataColumn(label: Text(strings.achatsColDate)),
                          DataColumn(label: Text(strings.achatsColFournisseur)),
                          DataColumn(label: Text(strings.achatsColTotalTtc), numeric: true),
                          DataColumn(label: Text(strings.achatsColStatut)),
                          const DataColumn(label: Text('')),
                        ],
                        rows: [for (final a in achats) _row(context, ref, strings, a, canEdit)],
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

  DataRow _row(BuildContext context, WidgetRef ref, AppStrings strings, AchatSummary achat, bool canEdit) {
    final doc = achat.document;
    final isDraft = doc.statut == 'DRAFT';

    return DataRow(
      cells: [
        DataCell(Text(doc.numero == null ? strings.achatsStatusDraft : '${doc.numero}/${doc.annee}')),
        DataCell(Text(_dateFormat.format(doc.date))),
        DataCell(Text(achat.fournisseurNom)),
        DataCell(Text(_amountFormat.format(doc.totalTtc / 100))),
        DataCell(_StatusChip(statut: doc.statut)),
        DataCell(
          canEdit
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility_outlined, size: 20),
                      tooltip: isDraft ? strings.edit : strings.achatsView,
                      onPressed: () => _openForm(context, ref, doc),
                    ),
                    if (isDraft) ...[
                      IconButton(
                        icon: Icon(Icons.check_circle_outline, size: 20, color: AppTheme.primaryGreen),
                        tooltip: strings.achatsValidateAction,
                        onPressed: () => _validate(context, ref, strings, doc),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                        tooltip: strings.delete,
                        onPressed: () => _delete(context, ref, strings, doc),
                      ),
                    ],
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Future<void> _openForm(BuildContext context, WidgetRef ref, Document document) async {
    final lines = await ref.read(achatsServiceProvider).watchLines(document.id).first;
    if (!context.mounted) return;
    showDialog(context: context, builder: (_) => AchatFormDialog(document: document, initialLines: lines));
  }

  Future<void> _validate(BuildContext context, WidgetRef ref, AppStrings strings, Document document) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.achatsValidateTitle,
      message: strings.achatsValidateMessage,
      confirmLabel: strings.achatsValidateAction,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(achatsServiceProvider).validate(actingUser: actingUser, documentId: document.id);
      if (context.mounted) showSuccessSnackbar(context, strings.achatsEntryValidated);
    } catch (e) {
      final message = e is StateError ? e.message : strings.achatsErrorValidating;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AppStrings strings, Document document) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.achatsDeleteDraftTitle,
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(achatsServiceProvider).deleteDraft(actingUser: actingUser, documentId: document.id);
      if (context.mounted) showSuccessSnackbar(context, strings.achatsDraftDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}

class _StatusChip extends ConsumerWidget {
  const _StatusChip({required this.statut});

  final String statut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isValidated = statut == 'VALIDATED';
    final color = isValidated ? AppTheme.primaryGreen : Colors.grey;
    return Chip(
      label: Text(isValidated ? strings.achatsStatusValidated : strings.achatsStatusDraft),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}
