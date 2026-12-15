import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';

/// One dashboard stat card: label, big readable amount, optional subtitle.
/// Each metric gets its own accent color and a badge icon so the dashboard
/// reads at a glance instead of as a wall of identical green cards. The
/// amount counts up from zero (and re-animates towards new values on
/// refresh) instead of just appearing.
class FinanceCard extends StatelessWidget {
  const FinanceCard({
    super.key,
    required this.label,
    required this.amount,
    this.subtitle,
    this.icon = Icons.insights_rounded,
    this.accentColor = AppTheme.primaryGreen,
    this.negative = false,
  });

  final String label;
  final double amount;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final bool negative;

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final color = negative ? Theme.of(context).colorScheme.error : accentColor;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: amount),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, animatedAmount, child) => Text(
                _amountFormat.format(animatedAmount),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppTheme.spaceXs),
              Text(subtitle!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600)),
            ],
          ],
        ),
      ),
    );
  }
}
