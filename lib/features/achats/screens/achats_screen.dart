import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/pdf/achat_pdf.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../../database/app_database.dart';
import '../../../database/database_providers.dart';
import '../../auth/auth_providers.dart';
import '../../settings/settings_providers.dart';
import '../achats_providers.dart';
import '../achats_service.dart';
import '../widgets/achat_form_dialog.dart';

class AchatsScreen extends ConsumerWidget {
  const AchatsScreen({super.key});

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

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
                return ResponsiveTable(
                  emptyLabel: strings.achatsNoEntries,
                  columns: [
                    ResponsiveColumn(strings.achatsColType, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.achatsColNumero, flex: 1),
                    ResponsiveColumn(strings.achatsColDate, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.achatsColFournisseur, flex: 2),
                    ResponsiveColumn(
                      strings.achatsColTotalTtc,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                    ResponsiveColumn(strings.achatsColStatut, flex: 1),
                    ResponsiveColumn(strings.actions, flex: 2, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [for (final a in achats) _row(context, ref, strings, a, achats, canEdit)],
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
    AppStrings strings,
    AchatSummary achat,
    List<AchatSummary> all,
    bool canEdit,
  ) {
    final doc = achat.document;
    final isDraft = doc.statut == 'DRAFT';
    final isBonEntree = doc.type == 'BON_ENTREE';

    String? cancelledReference;
    if (doc.type == 'RETOUR_ACHAT' && doc.avoirOfId != null) {
      final original = all.where((a) => a.document.id == doc.avoirOfId).firstOrNull;
      if (original != null) cancelledReference = '${original.document.numero}/${original.document.annee}';
    }

    return [
      Text(
        doc.type == 'RETOUR_ACHAT' ? strings.achatsTypeRetour : strings.achatsTypeBonEntree,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        doc.numero == null ? strings.achatsStatusDraft : '${doc.numero}/${doc.annee}',
        overflow: TextOverflow.ellipsis,
      ),
      Text(_dateFormat.format(doc.date), overflow: TextOverflow.ellipsis),
      Text(achat.fournisseurNom, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
      Text(_amountFormat.format(doc.totalTtc), overflow: TextOverflow.ellipsis),
      _StatusCell(document: doc, cancelledReference: cancelledReference),
      canEdit
          ? Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              runSpacing: 4,
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility_outlined, size: 20),
                  tooltip: isDraft ? strings.edit : strings.achatsView,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _openForm(context, ref, doc),
                ),
                if (isDraft) ...[
                  IconButton(
                    icon: Icon(Icons.check_circle_outline, size: 20, color: AppTheme.primaryGreen),
                    tooltip: strings.achatsValidateAction,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _validate(context, ref, strings, doc),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                    tooltip: strings.delete,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _delete(context, ref, strings, doc),
                  ),
                ],
                if (!isDraft)
                  IconButton(
                    icon: const Icon(Icons.print_outlined, size: 20),
                    tooltip: strings.achatsPrintAction,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _print(context, ref, strings, doc, all),
                  ),
                if (isBonEntree && !isDraft)
                  _RetourButton(bonEntreeId: doc.id, onPressed: () => _createRetour(context, ref, strings, doc)),
              ],
            )
          : const SizedBox.shrink(),
    ];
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

  Future<void> _createRetour(BuildContext context, WidgetRef ref, AppStrings strings, Document document) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.achatsCreateRetourTitle,
      message: strings.achatsCreateRetourMessage,
      confirmLabel: strings.achatsCreateRetourConfirmLabel,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(achatsServiceProvider).createReturn(actingUser: actingUser, bonEntreeId: document.id);
      if (context.mounted) showSuccessSnackbar(context, strings.achatsRetourCreated);
    } catch (e) {
      final message = e is StateError ? e.message : strings.achatsErrorCreatingRetour;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }

  Future<void> _print(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
    Document document,
    List<AchatSummary> all,
  ) async {
    try {
      final db = ref.read(databaseProvider);
      final fournisseur =
          await (db.select(db.fournisseurs)..where((f) => f.id.equals(document.tiersId))).getSingle();
      final lines = await ref.read(achatsServiceProvider).watchLines(document.id).first;
      final settings = ref.read(settingsMapProvider).valueOrNull ?? {};

      String? cancelledReference;
      if (document.type == 'RETOUR_ACHAT' && document.avoirOfId != null) {
        final original = all.where((a) => a.document.id == document.avoirOfId).firstOrNull;
        if (original != null) {
          cancelledReference = '${original.document.numero}/${original.document.annee}';
        }
      }

      await printAchatDocument(
        document: document,
        lines: lines,
        fournisseur: fournisseur,
        coopSettings: settings,
        cancelledReference: cancelledReference,
      );
    } catch (e) {
      if (context.mounted) showErrorSnackbar(context, strings.achatsErrorPrinting);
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
    if (document.type == 'RETOUR_ACHAT') {
      return Chip(
        label: Text(
          cancelledReference == null
              ? strings.achatsTypeRetour
              : strings.achatsRetourCancelsBonEntree(cancelledReference!),
        ),
        backgroundColor: Colors.orange.withValues(alpha: 0.12),
        labelStyle: const TextStyle(color: Colors.orange),
        visualDensity: VisualDensity.compact,
      );
    }
    final isValidated = document.statut == 'VALIDATED';
    final color = isValidated ? AppTheme.primaryGreen : Colors.grey;
    return Chip(
      label: Text(isValidated ? strings.achatsStatusValidated : strings.achatsStatusDraft),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}

/// Shows the Retour action, or a "déjà annulé" badge once one already
/// exists — a validated Bon d'entrée is never edited, so this is the only
/// way to know. Mirrors `_AvoirButton` in `ventes_screen.dart`.
class _RetourButton extends ConsumerWidget {
  const _RetourButton({required this.bonEntreeId, required this.onPressed});

  final int bonEntreeId;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retourAsync = ref.watch(achatReturnProvider(bonEntreeId));
    final retour = retourAsync.valueOrNull;
    final strings = ref.watch(appStringsProvider);
    if (retour != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Tooltip(
          message: strings.achatsAlreadyCancelledByRetour,
          child: const Icon(Icons.block, size: 18, color: Colors.grey),
        ),
      );
    }
    return IconButton(
      icon: const Icon(Icons.undo, size: 20, color: Colors.orange),
      tooltip: strings.achatsCreateRetourTooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    );
  }
}
