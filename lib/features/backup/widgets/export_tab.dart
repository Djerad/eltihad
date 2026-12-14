import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/excel/report_excel.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/auth_providers.dart';
import '../backup_providers.dart';

/// Exports every table to one Excel workbook, one sheet each, excluding
/// password hashes (CLAUDE.md "Export": "for the client's archives").
class ExportTab extends ConsumerStatefulWidget {
  const ExportTab({super.key});

  @override
  ConsumerState<ExportTab> createState() => _ExportTabState();
}

class _ExportTabState extends ConsumerState<ExportTab> {
  bool _running = false;

  Future<void> _export() async {
    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    final strings = ref.read(appStringsProvider);

    setState(() => _running = true);
    try {
      final bytes = await ref.read(backupServiceProvider).exportAllDataToExcel(actingUser: actingUser);
      final path = await saveReportExcel(fileNamePrefix: 'ettahadi_export_complet', bytes: bytes);
      if (!mounted) return;
      if (path != null) showSuccessSnackbar(context, strings.backupExportCreatedMessage(path));
    } catch (e) {
      final message = e is StateError ? e.message : strings.backupExportError;
      if (mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canExport = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.table_chart_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: AppTheme.spaceMd),
          Text(strings.backupExportTitle, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppTheme.spaceSm),
          SizedBox(
            width: 460,
            child: Text(
              strings.backupExportDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          if (canExport)
            FilledButton.icon(
              onPressed: _running ? null : _export,
              icon: _running
                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.download_outlined),
              label: Text(strings.backupExportButton),
            ),
        ],
      ),
    );
  }
}
