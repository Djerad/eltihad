import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/locale_providers.dart';
import '../theme/app_theme.dart';

/// Empty page shown for every feature screen until it is implemented in a
/// later phase. Each feature's real screen (e.g. `EleveursScreen`) wraps
/// this widget so the sidebar routing already works in Phase 0.
class PlaceholderPage extends ConsumerWidget {
  const PlaceholderPage({super.key, required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? Icons.construction, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: AppTheme.spaceMd),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            strings.comingSoon,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
