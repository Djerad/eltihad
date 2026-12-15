import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_logo.dart';
import '../dashboard_providers.dart';
import '../widgets/finance_card.dart';
import '../widgets/turnover_chart.dart';

/// Turnover, gross/net profit, cash and créances for the current month
/// (CLAUDE.md Phase 5). Hidden from CAISSIER at the nav level.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static final _amountFormat = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'DA',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final now = DateTime.now();
    final period = (
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 0),
    );

    final financeAsync = ref.watch(dashboardFinanceProvider(period));
    final cashAsync = ref.watch(cashBalanceNowProvider);
    final creancesAsync = ref.watch(totalCreancesProvider);
    final monthlyAsync = ref.watch(monthlyTurnoverProvider(6));

    void refresh() {
      ref.invalidate(dashboardFinanceProvider(period));
      ref.invalidate(cashBalanceNowProvider);
      ref.invalidate(totalCreancesProvider);
      ref.invalidate(monthlyTurnoverProvider(6));
    }

    final columns = Responsive.dashboardCardsPerRow(Responsive.of(context));

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Responsive.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.sidebarColor, AppTheme.primaryGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: const AppLogo(size: 36),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.navDashboard,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          Text(
                            DateFormat('MMMM yyyy', 'fr_FR').format(now),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      tooltip: strings.dashboardRefresh,
                      onPressed: refresh,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spaceLg),
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = AppTheme.spaceMd;
                  final cardWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: financeAsync.when(
                          data: (f) => FinanceCard(
                            label: strings.dashboardTurnover,
                            amount: f.turnover.toDouble(),
                            subtitle: strings.dashboardTurnoverSubtitle(
                              _amountFormat.format(f.milkMargin),
                            ),
                            icon: Icons.payments_rounded,
                            accentColor: AppTheme.primaryGreen,
                          ),
                          loading: () => const _LoadingCard(),
                          error: (error, _) => _ErrorCard(message: strings.errorLabel(error)),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: financeAsync.when(
                          data: (f) => FinanceCard(
                            label: strings.dashboardGrossProfit,
                            amount: f.grossProfit.toDouble(),
                            subtitle: strings.dashboardGrossProfitSubtitle,
                            icon: Icons.show_chart_rounded,
                            accentColor: const Color(0xFF1565C0),
                            negative: f.grossProfit < 0,
                          ),
                          loading: () => const _LoadingCard(),
                          error: (error, _) => _ErrorCard(message: strings.errorLabel(error)),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: financeAsync.when(
                          data: (f) => FinanceCard(
                            label: strings.dashboardNetProfit,
                            amount: f.netProfit.toDouble(),
                            subtitle: strings.dashboardNetProfitSubtitle(
                              _amountFormat.format(f.totalExpenses),
                            ),
                            icon: Icons.savings_rounded,
                            accentColor: const Color(0xFF6A1B9A),
                            negative: f.netProfit < 0,
                          ),
                          loading: () => const _LoadingCard(),
                          error: (error, _) => _ErrorCard(message: strings.errorLabel(error)),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: cashAsync.when(
                          data: (balance) => FinanceCard(
                            label: strings.dashboardCashBalance,
                            amount: balance.toDouble(),
                            icon: Icons.account_balance_wallet_rounded,
                            accentColor: const Color(0xFFB8860B),
                            negative: balance < 0,
                          ),
                          loading: () => const _LoadingCard(),
                          error: (error, _) => _ErrorCard(message: strings.errorLabel(error)),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: creancesAsync.when(
                          data: (total) => FinanceCard(
                            label: strings.dashboardClientDebts,
                            amount: total.toDouble(),
                            icon: Icons.receipt_long_rounded,
                            accentColor: const Color(0xFFD84315),
                          ),
                          loading: () => const _LoadingCard(),
                          error: (error, _) => _ErrorCard(message: strings.errorLabel(error)),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppTheme.spaceLg),
              monthlyAsync.when(
                data: (monthly) => TurnoverChart(data: monthly),
                loading: () => const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Text(strings.errorLabel(error)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(AppTheme.spaceMd),
        child: SizedBox(
          height: 72,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Text(message, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
