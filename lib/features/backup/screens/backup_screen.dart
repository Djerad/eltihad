import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/audit_log_tab.dart';
import '../widgets/backup_history_tab.dart';
import '../widgets/backup_tab.dart';
import '../widgets/export_tab.dart';
import '../widgets/restore_tab.dart';

/// Full Backup & Restore module (CLAUDE.md Phase 7): manual/automatic
/// backup, history, restore, audit log viewer, and the all-data Excel
/// export. The nav item itself is ADMIN/GERANT only (see [appNavItems])
/// — none of these actions are CAISSIER data-entry scope.
class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return DefaultTabController(
      length: 5,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              labelColor: AppTheme.primaryGreen,
              indicatorColor: AppTheme.primaryGreen,
              tabs: [
                Tab(text: strings.backupTabSauvegarde),
                Tab(text: strings.backupTabHistorique),
                Tab(text: strings.backupTabRestauration),
                Tab(text: strings.backupTabAuditLog),
                Tab(text: strings.backupTabExport),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [BackupTab(), BackupHistoryTab(), RestoreTab(), AuditLogTab(), ExportTab()],
            ),
          ),
        ],
      ),
    );
  }
}
