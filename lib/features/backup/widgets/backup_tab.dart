import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/settings_keys.dart';
import '../../auth/auth_providers.dart';
import '../../settings/settings_providers.dart';
import '../backup_providers.dart';
import 'backup_settings_dialog.dart';

/// Manual "Sauvegarder maintenant" plus a summary of the automatic backup
/// configuration (CLAUDE.md "Manual backup" / "Automatic backup").
class BackupTab extends ConsumerStatefulWidget {
  const BackupTab({super.key});

  @override
  ConsumerState<BackupTab> createState() => _BackupTabState();
}

class _BackupTabState extends ConsumerState<BackupTab> {
  bool _running = false;

  Future<void> _backupNow() async {
    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    final strings = ref.read(appStringsProvider);

    setState(() => _running = true);
    try {
      final file = await ref.read(backupServiceProvider).backupNow(actingUser: actingUser);
      if (!mounted) return;
      if (file != null) {
        showSuccessSnackbar(context, strings.backupCreatedMessage(file.path));
      }
    } catch (e) {
      final message = e is StateError ? e.message : strings.backupErrorGeneric;
      if (mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canManage = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final settingsAsync = ref.watch(settingsMapProvider);
    final strings = ref.watch(appStringsProvider);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.backup_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: AppTheme.spaceMd),
          Text(strings.backupTabSauvegarde, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppTheme.spaceSm),
          SizedBox(
            width: 460,
            child: Text(
              strings.backupDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          if (canManage)
            FilledButton.icon(
              onPressed: _running ? null : _backupNow,
              icon: _running
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(strings.backupNowButton),
            ),
          const SizedBox(height: AppTheme.spaceLg),
          settingsAsync.when(
            data: (values) {
              final enabled = values[SettingsKeys.backupAutoEnabled] == 'true';
              final folder = values[SettingsKeys.backupFolder] ?? '';
              return Column(
                children: [
                  Text(
                    enabled
                        ? strings.backupAutoStatusEnabled(folder.isEmpty ? strings.backupNotConfigured : folder)
                        : strings.backupAutoStatusDisabled,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (canManage)
                    TextButton(
                      onPressed: () => showDialog(context: context, builder: (_) => const BackupSettingsDialog()),
                      child: Text(strings.backupSettingsTitle),
                    ),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
