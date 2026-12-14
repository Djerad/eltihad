import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/search_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../fournisseurs_providers.dart';
import '../widgets/fournisseur_form_dialog.dart';

class FournisseursScreen extends ConsumerStatefulWidget {
  const FournisseursScreen({super.key});

  @override
  ConsumerState<FournisseursScreen> createState() => _FournisseursScreenState();
}

class _FournisseursScreenState extends ConsumerState<FournisseursScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fournisseursAsync = ref.watch(fournisseursListProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SearchField(
              controller: _searchController,
              hintText: strings.fournisseursSearchHint,
              onChanged: (value) => setState(() => _query = value.toLowerCase()),
            ),
            const Spacer(),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const FournisseurFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.fournisseursNewLabel),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: fournisseursAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (fournisseurs) {
                final filtered = _query.isEmpty
                    ? fournisseurs
                    : fournisseurs.where((f) => f.nom.toLowerCase().contains(_query)).toList();

                if (filtered.isEmpty) {
                  return Center(child: Text(strings.fournisseursEmptyLabel));
                }

                return SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(strings.fournisseursFieldNom)),
                          DataColumn(label: Text(strings.fournisseursFieldRc)),
                          DataColumn(label: Text(strings.fournisseursFieldTelephone)),
                          DataColumn(label: Text(strings.fournisseursFieldAdresse)),
                          const DataColumn(label: Text('')),
                        ],
                        rows: [for (final f in filtered) _row(context, strings, f, canEdit)],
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

  DataRow _row(BuildContext context, AppStrings strings, Fournisseur fournisseur, bool canEdit) {
    return DataRow(
      cells: [
        DataCell(Text(fournisseur.nom)),
        DataCell(Text(fournisseur.rc ?? '')),
        DataCell(Text(fournisseur.telephone ?? '')),
        DataCell(Text(fournisseur.adresse ?? '', overflow: TextOverflow.ellipsis)),
        DataCell(
          canEdit
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => FournisseurFormDialog(fournisseur: fournisseur),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                      onPressed: () => _delete(context, strings, fournisseur),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, AppStrings strings, Fournisseur fournisseur) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.fournisseursDeleteTitle(fournisseur.nom),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(fournisseursServiceProvider).delete(actingUser: actingUser, id: fournisseur.id);
      if (context.mounted) showSuccessSnackbar(context, strings.fournisseursDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
