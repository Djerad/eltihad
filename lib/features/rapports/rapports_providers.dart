import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/database_providers.dart';
import '../achats/achats_providers.dart';
import '../depenses/depenses_providers.dart';
import '../lait/lait_providers.dart';
import '../ventes/ventes_providers.dart';
import 'rapports_service.dart';

final rapportsServiceProvider = Provider<RapportsService>(
  (ref) => RapportsService(
    ref.watch(databaseProvider),
    ref.watch(ventesServiceProvider),
    ref.watch(achatsServiceProvider),
    ref.watch(laitServiceProvider),
    ref.watch(depensesServiceProvider),
  ),
);

typedef ReportQuery = ({ReportType type, DateTime start, DateTime end});

final reportResultProvider = FutureProvider.family<ReportResult, ReportQuery>(
  (ref, query) => ref.watch(rapportsServiceProvider).report(query.type, start: query.start, end: query.end),
);

final globalSearchProvider = FutureProvider.family<List<SearchResult>, String>(
  (ref, query) => ref.watch(rapportsServiceProvider).search(query),
);
