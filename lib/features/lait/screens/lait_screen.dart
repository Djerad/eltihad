import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import 'laiteries_screen.dart';
import 'milk_deliveries_screen.dart';
import 'milk_entry_screen.dart';
import 'milk_statements_screen.dart';

/// Full milk module (CLAUDE.md Phase 4): daily entry, dairies, deliveries,
/// and breeder statements.
class LaitScreen extends ConsumerWidget {
  const LaitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return DefaultTabController(
      length: 4,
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
                Tab(icon: const Icon(Icons.edit_calendar_rounded, size: 20), text: strings.laitTabEntry),
                Tab(icon: const Icon(Icons.factory_rounded, size: 20), text: strings.laitTabLaiteries),
                Tab(icon: const Icon(Icons.local_shipping_rounded, size: 20), text: strings.laitTabDeliveries),
                Tab(icon: const Icon(Icons.receipt_long_rounded, size: 20), text: strings.laitTabStatements),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          const Expanded(
            child: TabBarView(
              children: [
                MilkEntryScreen(),
                LaiteriesScreen(),
                MilkDeliveriesScreen(),
                MilkStatementsScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
