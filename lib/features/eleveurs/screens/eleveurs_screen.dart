import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../../core/widgets/search_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../../clients/clients_providers.dart';
import '../eleveurs_providers.dart';
import '../widgets/eleveur_form_dialog.dart';

class EleveursScreen extends ConsumerStatefulWidget {
  const EleveursScreen({super.key});

  @override
  ConsumerState<EleveursScreen> createState() => _EleveursScreenState();
}

class _EleveursScreenState extends ConsumerState<EleveursScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eleveursAsync = ref.watch(eleveursListProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);
    final linkedClients = ref.watch(clientsListProvider).valueOrNull ?? const <Client>[];
    final linkedClientByEleveurId = <int, Client>{
      for (final c in linkedClients)
        if (c.isEleveurId != null) c.isEleveurId!: c,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SearchField(
              controller: _searchController,
              hintText: strings.eleveursSearchHint,
              onChanged: (value) => setState(() => _query = value.toLowerCase()),
            ),
            const Spacer(),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const EleveurFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.eleveursNewLabel),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: eleveursAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (eleveurs) {
                final filtered = _query.isEmpty
                    ? eleveurs
                    : eleveurs
                        .where((e) =>
                            e.nom.toLowerCase().contains(_query) ||
                            (e.prenom ?? '').toLowerCase().contains(_query) ||
                            e.code.toLowerCase().contains(_query))
                        .toList();

                return ResponsiveTable(
                  emptyLabel: strings.eleveursEmptyLabel,
                  columns: [
                    ResponsiveColumn(strings.eleveursFieldCode, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.eleveursFieldNom, flex: 2),
                    ResponsiveColumn(strings.eleveursFieldPrenom, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.eleveursFieldTelephone, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.eleveursFieldAdresse, flex: 2, hideOnCompact: true),
                    ResponsiveColumn(strings.eleveursColRib, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.eleveursColStatut, flex: 1),
                    ResponsiveColumn(strings.actions, flex: 1, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [
                    for (final e in filtered) _row(context, strings, e, canEdit, linkedClientByEleveurId[e.id]),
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
    AppStrings strings,
    Eleveur eleveur,
    bool canEdit,
    Client? linkedClient,
  ) {
    return [
      Text(eleveur.code, overflow: TextOverflow.ellipsis),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              eleveur.nom,
              style: const TextStyle(fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (linkedClient != null) ...[
            const SizedBox(width: 4),
            Tooltip(
              message: strings.eleveursLinkedClientTooltip(linkedClient.nom),
              child: Icon(Icons.link, size: 16, color: AppTheme.primaryGreen),
            ),
          ],
        ],
      ),
      Text(eleveur.prenom ?? '', overflow: TextOverflow.ellipsis),
      Text(eleveur.telephone ?? '', overflow: TextOverflow.ellipsis),
      Text(eleveur.adresse ?? '', overflow: TextOverflow.ellipsis),
      _ribCell(eleveur, strings),
      Text(
        eleveur.active ? strings.eleveursStatusActive : strings.eleveursStatusInactive,
        style: TextStyle(color: eleveur.active ? AppTheme.primaryGreen : Colors.grey),
      ),
      canEdit
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  tooltip: strings.edit,
                  onPressed: () => showDialog(context: context, builder: (_) => EleveurFormDialog(eleveur: eleveur)),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                  tooltip: strings.delete,
                  onPressed: () => _delete(context, strings, eleveur),
                ),
              ],
            )
          : const SizedBox.shrink(),
    ];
  }

  /// Masked (section 9: "avoid exposing complete RIB values
  /// unnecessarily" — the dense list only ever shows the last 4 digits;
  /// the full value is visible in the edit dialog, which is already
  /// role-gated to ADMIN/GERANT).
  Widget _ribCell(Eleveur eleveur, AppStrings strings) {
    final rib = eleveur.rib;
    if (rib == null || rib.isEmpty) {
      return Tooltip(
        message: strings.eleveursRibMissingTooltip,
        child: Icon(Icons.warning_amber_rounded, size: 18, color: Colors.orange.shade700),
      );
    }
    return Text('•••• ${rib.substring(rib.length - 4)}', overflow: TextOverflow.ellipsis);
  }

  Future<void> _delete(BuildContext context, AppStrings strings, Eleveur eleveur) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.eleveursDeleteTitle(eleveur.nom),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(eleveursServiceProvider).delete(actingUser: actingUser, id: eleveur.id);
      if (context.mounted) showSuccessSnackbar(context, strings.eleveursDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
