import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../settings_providers.dart';
import 'user_form_dialog.dart';

/// Users & roles management (ADMIN only — see CLAUDE.md roles).
class UtilisateursTab extends ConsumerWidget {
  const UtilisateursTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(usersProvider);
    final strings = ref.watch(appStringsProvider);
    final roleLabels = {
      'ADMIN': strings.settingsRoleAdmin,
      'GERANT': strings.settingsRoleGerant,
      'CAISSIER': strings.settingsRoleCaissier,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => showDialog(context: context, builder: (_) => const UserFormDialog()),
              icon: const Icon(Icons.add),
              label: Text(strings.settingsNewUser),
            ),
          ),
        ),
        Expanded(
          child: usersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text(strings.errorLabel(error))),
            data: (users) {
              if (users.isEmpty) return Center(child: Text(strings.settingsNoUsers));
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(strings.settingsColIdentifiant)),
                    DataColumn(label: Text(strings.settingsColFullName)),
                    DataColumn(label: Text(strings.settingsColRole)),
                    DataColumn(label: Text(strings.settingsColStatus)),
                    const DataColumn(label: Text('')),
                  ],
                  rows: [for (final user in users) _row(context, ref, strings, roleLabels, user)],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  DataRow _row(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
    Map<String, String> roleLabels,
    User user,
  ) {
    final isSelf = ref.watch(currentUserProvider)?.id == user.id;

    return DataRow(
      cells: [
        DataCell(Text(user.username)),
        DataCell(Text(user.fullName)),
        DataCell(Text(roleLabels[user.role] ?? user.role)),
        DataCell(Text(
          user.active ? strings.settingsStatusActive : strings.settingsStatusDisabled,
          style: TextStyle(color: user.active ? AppTheme.primaryGreen : Colors.grey),
        )),
        DataCell(Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => showDialog(context: context, builder: (_) => UserFormDialog(user: user)),
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 20,
                color: isSelf ? Colors.grey.shade400 : Theme.of(context).colorScheme.error,
              ),
              onPressed: isSelf ? null : () => _delete(context, ref, strings, user),
              tooltip: isSelf ? strings.settingsCannotDeleteSelf : null,
            ),
          ],
        )),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AppStrings strings, User user) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.settingsDeleteUserTitle(user.username),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(settingsServiceProvider).deleteUser(actingUser: actingUser, id: user.id);
      if (context.mounted) showSuccessSnackbar(context, strings.settingsUserDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
