import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/informations_tab.dart';
import '../widgets/taux_tab.dart';
import '../widgets/unites_tab.dart';
import '../widgets/utilisateurs_tab.dart';

/// ADMIN-only settings: cooperative info, tax rates, users & roles.
/// Access is also gated at the sidebar/router level (see [AppShell]); the
/// underlying service calls additionally re-check the role themselves.
class ParametresScreen extends ConsumerWidget {
  const ParametresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              labelColor: AppTheme.primaryGreen,
              indicatorColor: AppTheme.primaryGreen,
              tabs: [
                Tab(text: strings.settingsTabInfo),
                Tab(text: strings.settingsTabTaux),
                Tab(text: strings.settingsTabUsers),
                Tab(text: strings.settingsTabUnites),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [InformationsTab(), TauxTab(), UtilisateursTab(), UnitesTab()],
            ),
          ),
        ],
      ),
    );
  }
}
