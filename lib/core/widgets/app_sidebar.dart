import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'app_logo.dart';
import 'nav_item.dart';

/// Fixed left sidebar navigation. Collapses to icons-only below the
/// Compact breakpoint, full width with labels above it.
///
/// Built from scratch (instead of Material's `NavigationRail`) because it
/// needs to scroll on short windows once there are many destinations, and
/// `NavigationRail` does not support that.
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const double collapsedWidth = 80;
  static const double extendedWidth = 220;

  @override
  Widget build(BuildContext context) {
    final extended = !Responsive.isCompact(context);

    return Container(
      width: extended ? extendedWidth : collapsedWidth,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTheme.sidebarColor, Color(0xFF123D14)],
        ),
      ),
      child: Column(
        children: [
          _Header(extended: extended),
          const Divider(color: Colors.white24, height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSm),
              children: [
                for (var i = 0; i < items.length; i++)
                  _SidebarTile(
                    item: items[i],
                    extended: extended,
                    selected: i == selectedIndex,
                    onTap: () => onSelect(i),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd),
        child: Row(
          mainAxisAlignment: extended ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            const AppLogo(size: 36),
            if (extended) ...[
              const SizedBox(width: AppTheme.spaceSm),
              Expanded(
                child: Text(
                  'ET-TAHADI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.extended,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool extended;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.white.withValues(alpha: 0.75);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: 2),
      child: Material(
        color: selected ? Colors.white.withValues(alpha: 0.16) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: extended ? AppTheme.spaceMd : AppTheme.spaceSm,
              vertical: 14,
            ),
            child: extended
                ? Row(
                    children: [
                      Icon(item.icon, color: color, size: 22),
                      const SizedBox(width: AppTheme.spaceMd),
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  )
                : Tooltip(
                    message: item.label,
                    child: Icon(item.icon, color: color, size: 22),
                  ),
          ),
        ),
      ),
    );
  }
}
