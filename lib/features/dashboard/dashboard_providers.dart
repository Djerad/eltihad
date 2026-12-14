import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/database_providers.dart';
import 'dashboard_service.dart';

final dashboardServiceProvider =
    Provider<DashboardService>((ref) => DashboardService(ref.watch(databaseProvider)));

typedef Period = ({DateTime start, DateTime end});

final dashboardFinanceProvider = FutureProvider.family<PeriodFinance, Period>(
  (ref, period) => ref.watch(dashboardServiceProvider).computeFinance(start: period.start, end: period.end),
);

final cashBalanceNowProvider = FutureProvider<int>((ref) => ref.watch(dashboardServiceProvider).computeCashBalanceNow());

final totalCreancesProvider = FutureProvider<int>((ref) => ref.watch(dashboardServiceProvider).computeTotalCreances());

final monthlyTurnoverProvider = FutureProvider.family<List<MonthlyTurnover>, int>(
  (ref, months) => ref.watch(dashboardServiceProvider).watchMonthlyTurnover(months: months),
);
