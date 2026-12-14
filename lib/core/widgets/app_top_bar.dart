import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/locale_providers.dart';
import '../theme/app_theme.dart';

/// Top bar: current page title on the left, connected user and date on the
/// right (see CLAUDE.md "Fixed left sidebar navigation; top bar with user
/// + date"). "Left"/"right" mirror automatically in Arabic (RTL).
class AppTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, required this.title, required this.userName, this.onLogout});

  final String title;
  final String userName;
  final VoidCallback? onLogout;

  static const double barHeight = 64;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(isArabicProvider);
    final strings = ref.watch(appStringsProvider);
    final dateStr = DateFormat('EEEE d MMMM yyyy', isAr ? 'ar' : 'fr_FR').format(DateTime.now());

    return Container(
      height: barHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Text(
            dateStr,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
          ),
          const SizedBox(width: AppTheme.spaceLg),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.primaryGreen,
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : '?',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          Text(userName, overflow: TextOverflow.ellipsis),
          if (onLogout != null) ...[
            const SizedBox(width: AppTheme.spaceSm),
            IconButton(
              icon: const Icon(Icons.logout, size: 20),
              tooltip: strings.logout,
              onPressed: onLogout,
            ),
          ],
        ],
      ),
    );
  }
}
