import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/auth_providers.dart';
import '../settings_providers.dart';
import 'unite_form_dialog.dart';

/// Configurable list of product units (Qx, Sac 50kg, Kg...) shown in the
/// produit form's unit dropdown. Same shape as expense categories.
class UnitesTab extends ConsumerWidget {
  const UnitesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unitesAsync = ref.watch(produitUnitesListProvider);
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Spacer(),
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const UniteFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.settingsUniteNew),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Expanded(
            child: Card(
              child: unitesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text(strings.errorLabel(error))),
                data: (unites) {
                  if (unites.isEmpty) {
                    return Center(child: Text(strings.settingsNoUnites));
                  }
                  return ListView.separated(
                    itemCount: unites.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final unite = unites[index];
                      return ListTile(
                        title: Text(unite.nom),
                        trailing: IconButton(
                          icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                          onPressed: () => _delete(context, ref, unite.id, unite.nom),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, int id, String nom) async {
    final strings = ref.read(appStringsProvider);
    final confirmed = await confirmDialog(
      context,
      title: strings.settingsDeleteUniteTitle(nom),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(settingsServiceProvider).deleteUnite(actingUser: actingUser, id: id);
      if (context.mounted) showSuccessSnackbar(context, strings.settingsUniteDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
