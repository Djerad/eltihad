import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/auth_providers.dart';
import '../backup_providers.dart';
import '../backup_service.dart';

/// Shows the backup's manifest info and asks for the ADMIN password
/// before restoring (CLAUDE.md: "show manifest info ... confirm with
/// ADMIN password"). The actual restore ends the process (see
/// [BackupService.restore]), so there is nothing to navigate back to on
/// success.
class RestoreConfirmDialog extends ConsumerStatefulWidget {
  const RestoreConfirmDialog({super.key, required this.etbPath, required this.manifest});

  final String etbPath;
  final BackupManifestPreview manifest;

  @override
  ConsumerState<RestoreConfirmDialog> createState() => _RestoreConfirmDialogState();
}

class _RestoreConfirmDialogState extends ConsumerState<RestoreConfirmDialog> {
  final _passwordController = TextEditingController();
  bool _restoring = false;

  static final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    final strings = ref.read(appStringsProvider);

    setState(() => _restoring = true);
    try {
      await ref.read(backupServiceProvider).restore(
            actingUser: actingUser,
            etbPath: widget.etbPath,
            adminPassword: _passwordController.text,
          );
      // The process exits on success (see BackupService._restartApp) —
      // nothing left to do here in the success path.
    } catch (e) {
      final message = e is StateError ? e.message : strings.backupRestoreError;
      if (mounted) showErrorSnackbar(context, message);
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final m = widget.manifest;
    final totalRecords = m.recordCounts.values.fold<int>(0, (sum, c) => sum + c);

    return AlertDialog(
      title: Text(strings.backupRestoreConfirmTitle),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.backupManifestDate(_dateTimeFormat.format(m.date))),
            Text(strings.backupManifestCreatedBy(m.user, strings.backupTypeLabel(m.type))),
            Text(strings.backupManifestAppVersion(m.appVersion)),
            Text(strings.backupManifestTotalRecords(totalRecords)),
            const SizedBox(height: AppTheme.spaceMd),
            Text(
              strings.backupRestoreWarning,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: AppTheme.spaceMd),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: strings.backupAdminPasswordLabel),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: _restoring ? null : _confirm,
          child: _restoring
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(strings.backupRestoreButton),
        ),
      ],
    );
  }
}
