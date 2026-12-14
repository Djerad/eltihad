import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/achats/screens/achats_screen.dart';
import '../../features/backup/screens/backup_screen.dart';
import '../../features/caisse/screens/caisse_screen.dart';
import '../../features/clients/screens/clients_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/depenses/screens/depenses_screen.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/eleveurs/screens/eleveurs_screen.dart';
import '../../features/fournisseurs/screens/fournisseurs_screen.dart';
import '../../features/lait/screens/lait_screen.dart';
import '../../features/produits/screens/produits_screen.dart';
import '../../features/rapports/screens/rapports_screen.dart';
import '../../features/settings/screens/parametres_screen.dart';
import '../../features/stock/screens/stock_screen.dart';
import '../../features/ventes/screens/ventes_screen.dart';
import '../../features/virements/screens/virements_screen.dart';
import '../providers/locale_providers.dart';
import '../providers/navigation_providers.dart';
import '../strings/app_strings.dart';
import '../theme/app_theme.dart';
import 'app_sidebar.dart';
import 'app_top_bar.dart';
import 'nav_item.dart';

const _adminOnly = ['ADMIN'];
const _notCaissier = ['ADMIN', 'GERANT'];

/// Every sidebar destination, in display order. Shared by [AppSidebar] (for
/// icons/labels) and [AppShell] (to pick which page to show). Some items
/// are role-restricted (see CLAUDE.md roles: CAISSIER cannot see profit or
/// dashboard financials; users/settings are ADMIN only).
///
/// Built from the current [AppStrings] (not a top-level constant) so labels
/// switch immediately when the language setting changes.
List<NavItem> buildNavItems(AppStrings strings) => [
      NavItem(
        label: strings.navDashboard,
        icon: Icons.dashboard,
        pageBuilder: (_) => const DashboardScreen(),
        roles: _notCaissier,
      ),
      NavItem(label: strings.navEleveurs, icon: Icons.groups, pageBuilder: (_) => const EleveursScreen()),
      NavItem(label: strings.navClients, icon: Icons.storefront, pageBuilder: (_) => const ClientsScreen()),
      NavItem(
        label: strings.navFournisseurs,
        icon: Icons.local_shipping,
        pageBuilder: (_) => const FournisseursScreen(),
      ),
      NavItem(label: strings.navProduits, icon: Icons.inventory_2, pageBuilder: (_) => const ProduitsScreen()),
      NavItem(label: strings.navStock, icon: Icons.warehouse, pageBuilder: (_) => const StockScreen()),
      NavItem(label: strings.navVentes, icon: Icons.point_of_sale, pageBuilder: (_) => const VentesScreen()),
      NavItem(label: strings.navAchats, icon: Icons.shopping_cart, pageBuilder: (_) => const AchatsScreen()),
      NavItem(label: strings.navLait, icon: Icons.water_drop, pageBuilder: (_) => const LaitScreen()),
      NavItem(
        label: strings.navCaisse,
        icon: Icons.account_balance_wallet,
        pageBuilder: (_) => const CaisseScreen(),
      ),
      NavItem(label: strings.navDepenses, icon: Icons.payments, pageBuilder: (_) => const DepensesScreen()),
      NavItem(
        label: strings.navVirements,
        icon: Icons.account_balance,
        pageBuilder: (_) => const VirementsScreen(),
        roles: _notCaissier,
      ),
      NavItem(
        label: strings.navRapports,
        icon: Icons.bar_chart,
        pageBuilder: (_) => const RapportsScreen(),
        roles: _notCaissier,
      ),
      NavItem(
        label: strings.navParametres,
        icon: Icons.settings,
        pageBuilder: (_) => const ParametresScreen(),
        roles: _adminOnly,
      ),
      NavItem(
        label: strings.navSauvegarde,
        icon: Icons.backup,
        pageBuilder: (_) => const BackupScreen(),
        roles: _notCaissier,
      ),
    ];

/// Main layout: fixed left sidebar + top bar + page content, used for every
/// screen once the user is logged in.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    // AppShell is only ever shown when logged in (see app.dart routing).
    final role = currentUser!.role;
    final strings = ref.watch(appStringsProvider);

    final navItems = buildNavItems(strings);
    final visibleItems = [for (final item in navItems) if (item.visibleFor(role)) item];
    final selectedIndex = ref.watch(selectedNavIndexProvider).clamp(0, visibleItems.length - 1);
    final current = visibleItems[selectedIndex];

    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            items: visibleItems,
            selectedIndex: selectedIndex,
            onSelect: (index) => ref.read(selectedNavIndexProvider.notifier).state = index,
          ),
          const VerticalDivider(width: 1, color: Color(0xFFE0E0E0)),
          Expanded(
            child: Column(
              children: [
                AppTopBar(
                  title: current.label,
                  userName: currentUser.fullName,
                  onLogout: () {
                    ref.read(selectedNavIndexProvider.notifier).state = 0;
                    ref.read(currentUserProvider.notifier).state = null;
                  },
                ),
                Expanded(
                  child: Container(
                    color: AppTheme.backgroundColor,
                    padding: const EdgeInsets.all(AppTheme.spaceLg),
                    child: current.pageBuilder(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
