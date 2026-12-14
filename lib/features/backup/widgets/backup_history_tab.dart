import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../database/settings_keys.dart';
import '../../settings/settings_providers.dart';
import '../backup_providers.dart';
import '../backup_service.dart';

/// Scans the configured backup folder and shows every `.etb` file found,
/// read from disk rather than a database table (CLAUDE.md "Backup history
/// screen") — see [BackupService.listBackups].
class BackupHistoryTab extends ConsumerWidget {
  const BackupHistoryTab({super.key});

  static final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsMapProvider);
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(strings.errorLabel(error))),
        data: (values) {
          final folder = values[SettingsKeys.backupFolder] ?? '';
          if (folder.isEmpty) {
            return Center(child: Text(strings.backupNoFolderConfigured));
          }
          return Consumer(
            builder: (context, ref, _) {
              final backupsAsync = ref.watch(backupListProvider(folder));
              return backupsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text(strings.errorLabel(error))),
                data: (backups) {
                  if (backups.isEmpty) {
                    return Center(child: Text(strings.backupNoneFound));
                  }
                  return SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text(strings.backupColDate)),
                            DataColumn(label: Text(strings.backupColSize)),
                            DataColumn(label: Text(strings.backupColType)),
                            DataColumn(label: Text(strings.backupColStatus)),
                            DataColumn(label: Text(strings.backupColFile)),
                          ],
                          rows: [for (final b in backups) _row(context, strings, b)],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  DataRow _row(BuildContext context, AppStrings strings, BackupInfo backup) {
    final ok = backup.status == 'OK';
    return DataRow(
      cells: [
        DataCell(Text(_dateTimeFormat.format(backup.date))),
        DataCell(Text(_formatSize(strings, backup.sizeBytes))),
        DataCell(Text(strings.backupTypeLabel(backup.type))),
        DataCell(Text(
          ok ? strings.backupStatusOk : strings.backupStatusCorrupted,
          style: TextStyle(color: ok ? AppTheme.primaryGreen : Theme.of(context).colorScheme.error),
        )),
        DataCell(Text(backup.path, overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  String _formatSize(AppStrings strings, int bytes) {
    if (bytes < 1024) return '$bytes ${strings.backupUnitOctet}';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} ${strings.backupUnitKo}';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ${strings.backupUnitMo}';
  }
}
