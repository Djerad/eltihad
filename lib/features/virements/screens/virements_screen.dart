import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/virement_export_tab.dart';
import '../widgets/virement_history_tab.dart';

/// Bank transfer management ("Virements bancaires"): generate a CPA
/// transfer export for a milk-payment period, and track exports through
/// to bank confirmation. ADMIN/GERANT only (see CLAUDE.md roles — gated
/// at the sidebar in `app_shell.dart`).
class VirementsScreen extends ConsumerWidget {
  const VirementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: TabBar(
              isScrollable: true,
              labelColor: AppTheme.primaryGreen,
              unselectedLabelColor: Colors.grey.shade600,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700),
              indicatorColor: AppTheme.primaryGreen,
              indicatorWeight: 3,
              tabs: [
                Tab(icon: const Icon(Icons.rule_rounded, size: 20), text: strings.virementsTabExport),
                Tab(icon: const Icon(Icons.history_rounded, size: 20), text: strings.virementsTabHistory),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          const Expanded(
            child: TabBarView(
              children: [
                VirementExportTab(),
                VirementHistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
