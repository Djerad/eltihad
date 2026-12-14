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
import '../laiteries_providers.dart';
import '../widgets/laiterie_form_dialog.dart';

/// Dairy (laiterie) management. Nested under the "Lait" sidebar entry
/// since there is no dedicated top-level folder for it in CLAUDE.md's
/// folder structure — Phase 4 will add the daily milk entry/delivery/
/// statement screens alongside this one.
class LaiteriesScreen extends ConsumerStatefulWidget {
  const LaiteriesScreen({super.key});

  @override
  ConsumerState<LaiteriesScreen> createState() => _LaiteriesScreenState();
}

class _LaiteriesScreenState extends ConsumerState<LaiteriesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final laiteriesAsync = ref.watch(laiteriesListProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SearchField(
              controller: _searchController,
              hintText: strings.laitSearchLaiterie,
              onChanged: (value) => setState(() => _query = value.toLowerCase()),
            ),
            const Spacer(),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const LaiterieFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.laitNewLaiterie),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: laiteriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (laiteries) {
                final filtered = _query.isEmpty
                    ? laiteries
                    : laiteries.where((l) => l.nom.toLowerCase().contains(_query)).toList();

                return ResponsiveTable(
                  emptyLabel: strings.laitNoLaiterie,
                  columns: [
                    ResponsiveColumn(strings.laitColNom, flex: 2),
                    ResponsiveColumn(strings.laitColTelephone, flex: 1),
                    ResponsiveColumn(strings.laitColAdresse, flex: 2, hideOnCompact: true),
                    ResponsiveColumn(strings.actions, flex: 1, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [for (final l in filtered) _row(context, l, canEdit, strings)],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _row(BuildContext context, Laiterie laiterie, bool canEdit, AppStrings strings) {
    return [
      Text(laiterie.nom, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
      Text(laiterie.telephone ?? '', overflow: TextOverflow.ellipsis),
      Text(laiterie.adresse ?? '', overflow: TextOverflow.ellipsis),
      canEdit
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  tooltip: strings.edit,
                  onPressed: () =>
                      showDialog(context: context, builder: (_) => LaiterieFormDialog(laiterie: laiterie)),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                  tooltip: strings.delete,
                  onPressed: () => _delete(context, laiterie, strings),
                ),
              ],
            )
          : const SizedBox.shrink(),
    ];
  }

  Future<void> _delete(BuildContext context, Laiterie laiterie, AppStrings strings) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.laitDeleteLaiterieTitle(laiterie.nom),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(laiteriesServiceProvider).delete(actingUser: actingUser, id: laiterie.id);
      if (context.mounted) showSuccessSnackbar(context, strings.laitLaiterieDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
