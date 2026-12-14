import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/auth_providers.dart';
import '../backup_providers.dart';
import 'restore_confirm_dialog.dart';

/// Entry point for restoring a `.etb` backup. Only ADMIN can restore
/// (CLAUDE.md), so this tab is gated at that level, not just by hiding
/// the button.
class RestoreTab extends ConsumerWidget {
  const RestoreTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(currentUserProvider)?.role == 'ADMIN';
    final strings = ref.watch(appStringsProvider);

    if (!isAdmin) {
      return Center(child: Text(strings.backupAdminOnlyMessage));
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restore_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: AppTheme.spaceMd),
          Text(strings.backupTabRestauration, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppTheme.spaceSm),
          SizedBox(
            width: 460,
            child: Text(
              strings.backupRestoreDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          FilledButton.icon(
            onPressed: () => _pickAndPreview(context, ref),
            icon: const Icon(Icons.file_open_outlined),
            label: Text(strings.backupRestoreButtonPick),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndPreview(BuildContext context, WidgetRef ref) async {
    final strings = ref.read(appStringsProvider);
    final file = await FilePicker.pickFile(
      dialogTitle: strings.backupPickFileDialogTitle,
      type: FileType.custom,
      allowedExtensions: const ['etb'],
    );
    if (file?.path == null) return;

    try {
      final manifest = await ref.read(backupServiceProvider).readManifest(file!.path!);
      if (!context.mounted) return;
      showDialog(
        context: context,
        builder: (_) => RestoreConfirmDialog(etbPath: file.path!, manifest: manifest),
      );
    } catch (e) {
      final message = e is StateError ? e.message : strings.backupInvalidFileError;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
