import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/settings_keys.dart';
import '../../settings/settings_providers.dart';

/// Configures the automatic backup (CLAUDE.md: "daily at app start/close
/// (configurable time) ... Keep the last 30 (configurable)"). The time is
/// a display hint only — the real trigger is "once per day, at the next
/// app start or close", not a precise background scheduler (no OS-level
/// task scheduler integration here).
class BackupSettingsDialog extends ConsumerStatefulWidget {
  const BackupSettingsDialog({super.key});

  @override
  ConsumerState<BackupSettingsDialog> createState() => _BackupSettingsDialogState();
}

class _BackupSettingsDialogState extends ConsumerState<BackupSettingsDialog> {
  final _folderController = TextEditingController();
  final _keepCountController = TextEditingController();
  final _timeController = TextEditingController();
  bool _autoEnabled = false;
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _folderController.dispose();
    _keepCountController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _loadIfNeeded(Map<String, String> values) {
    if (_loaded) return;
    _folderController.text = values[SettingsKeys.backupFolder] ?? '';
    _keepCountController.text = values[SettingsKeys.backupKeepCount] ?? '30';
    _timeController.text = values[SettingsKeys.backupAutoTime] ?? '18:00';
    _autoEnabled = values[SettingsKeys.backupAutoEnabled] == 'true';
    _loaded = true;
  }

  Future<void> _pickFolder() async {
    final strings = ref.read(appStringsProvider);
    final uri = await FilePicker.pickDirectory(dialogTitle: strings.backupPickFolderDialogTitle);
    if (uri != null) setState(() => _folderController.text = uri.toFilePath());
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(settingsServiceProvider).saveSettings({
        SettingsKeys.backupFolder: _folderController.text.trim(),
        SettingsKeys.backupAutoEnabled: _autoEnabled.toString(),
        SettingsKeys.backupKeepCount: _keepCountController.text.trim(),
        SettingsKeys.backupAutoTime: _timeController.text.trim(),
      });
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) showErrorSnackbar(context, ref.read(appStringsProvider).errorSaving);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsMapProvider);
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(strings.backupSettingsTitle),
      content: SizedBox(
        width: 480,
        child: settingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(strings.errorLabel(error)),
          data: (values) {
            _loadIfNeeded(values);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(strings.backupAutoEnabledSwitch),
                  value: _autoEnabled,
                  onChanged: (value) => setState(() => _autoEnabled = value),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _folderController,
                        readOnly: true,
                        decoration: InputDecoration(labelText: strings.backupFieldLocalFolder),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    OutlinedButton(onPressed: _pickFolder, child: Text(strings.backupChooseButton)),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _timeController,
                        decoration: InputDecoration(labelText: strings.backupFieldIndicativeTime),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _keepCountController,
                        decoration: InputDecoration(labelText: strings.backupFieldKeepCount),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Text(
                  strings.backupAutoExplanation,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(strings.save)),
      ],
    );
  }
}
