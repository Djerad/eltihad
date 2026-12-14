import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../dashboard_service.dart';

/// Bar chart of turnover for the last few months (CLAUDE.md Phase 5
/// "charts"). Bars grow in from zero on first appearance, then re-animate
/// smoothly to new values on refresh (`BarChart` animates any data change
/// on its own; the zero-to-real first frame is what needs the extra state).
class TurnoverChart extends ConsumerStatefulWidget {
  const TurnoverChart({super.key, required this.data});

  final List<MonthlyTurnover> data;

  @override
  ConsumerState<TurnoverChart> createState() => _TurnoverChartState();
}

class _TurnoverChartState extends ConsumerState<TurnoverChart> {
  bool _grown = false;

  static final _monthFormat = DateFormat('MMM', 'fr_FR');
  static final _amountFormat = NumberFormat.compactCurrency(locale: 'fr_FR', symbol: 'DA');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _grown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final data = widget.data;
    if (data.isEmpty) return const SizedBox.shrink();

    final maxValue = data.map((d) => d.turnover).reduce((a, b) => a > b ? a : b);
    final maxY = maxValue <= 0 ? 1.0 : maxValue / 100 * 1.2;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.dashboardTurnoverChartTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppTheme.spaceMd),
            SizedBox(
              height: 220,
              child: BarChart(
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: const FlGridData(drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppTheme.sidebarColor,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                        _amountFormat.format(rod.toY),
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 56,
                        getTitlesWidget: (value, meta) =>
                            Text(_amountFormat.format(value), style: const TextStyle(fontSize: 9)),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= data.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(_monthFormat.format(data[index].month), style: const TextStyle(fontSize: 11)),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < data.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: _grown ? data[i].turnover / 100 : 0,
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [AppTheme.primaryGreen, AppTheme.sidebarColor],
                            ),
                            width: 24,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
