import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/global_search_tab.dart';
import '../widgets/reports_tab.dart';

/// Reports by period and global search (CLAUDE.md Phase 6). Already
/// hidden from CAISSIER at the nav level (dashboard financials scope).
class RapportsScreen extends ConsumerWidget {
  const RapportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              labelColor: AppTheme.primaryGreen,
              indicatorColor: AppTheme.primaryGreen,
              tabs: [
                Tab(text: strings.navRapports),
                Tab(text: strings.rapportsSearchTabLabel),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(children: [ReportsTab(), GlobalSearchTab()]),
          ),
        ],
      ),
    );
  }
}
