import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../settings/settings_providers.dart';
import '../backup_providers.dart';

/// Every sensitive action logged by the app (CLAUDE.md rule 8: validate,
/// cancel, delete, login, backup...).
class AuditLogTab extends ConsumerWidget {
  const AuditLogTab({super.key});

  static final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(auditLogProvider);
    final usersAsync = ref.watch(usersProvider);
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(strings.errorLabel(error))),
        data: (logs) {
          if (logs.isEmpty) {
            return Center(child: Text(strings.backupAuditLogEmpty));
          }
          final usersById = {for (final u in usersAsync.valueOrNull ?? []) u.id: u.fullName};
          return SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(strings.backupColDate)),
                    DataColumn(label: Text(strings.backupColUser)),
                    DataColumn(label: Text(strings.backupColAction)),
                    DataColumn(label: Text(strings.backupColEntity)),
                    DataColumn(label: Text(strings.backupColDetails)),
                  ],
                  rows: [
                    for (final log in logs)
                      DataRow(cells: [
                        DataCell(Text(_dateTimeFormat.format(log.createdAt))),
                        DataCell(Text(
                          log.userId == null ? strings.backupSystemUser : (usersById[log.userId] ?? '#${log.userId}'),
                        )),
                        DataCell(Text(log.action)),
                        DataCell(Text(_entityLabel(log.entity, log.entityId))),
                        DataCell(Text(log.details ?? '', overflow: TextOverflow.ellipsis)),
                      ]),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _entityLabel(String? entity, int? entityId) {
    if (entity == null) return '';
    return entityId == null ? entity : '$entity #$entityId';
  }
}
