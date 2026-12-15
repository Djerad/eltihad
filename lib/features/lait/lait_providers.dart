import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'lait_service.dart';

final laitServiceProvider = Provider<LaitService>((ref) => LaitService(ref.watch(databaseProvider)));

final milkCollectionsForDateProvider = StreamProvider.family<List<MilkCollection>, DateTime>(
  (ref, date) => ref.watch(laitServiceProvider).watchCollectionsForDate(date),
);

final milkDeliveriesListProvider =
    StreamProvider<List<MilkDelivery>>((ref) => ref.watch(laitServiceProvider).watchDeliveries());

final milkStatementsListProvider =
    StreamProvider<List<StatementSummary>>((ref) => ref.watch(laitServiceProvider).watchStatements());

/// The collected-vs-delivered gap for a period. Recomputes whenever
/// deliveries change (watched below) or the period itself changes; call
/// `ref.invalidate` on it to force a refresh after editing a collection.
final milkGapProvider = FutureProvider.family<double, ({DateTime start, DateTime end})>((ref, period) {
  ref.watch(milkDeliveriesListProvider);
  return ref.watch(laitServiceProvider).watchGap(start: period.start, end: period.end);
});

/// Milk still available to deliver on a given date (see
/// `LaitService.availableMilkOn`), shown live in the delivery dialog.
/// Recomputes whenever deliveries change or the date/excluded-id changes.
final availableMilkProvider =
    FutureProvider.family<double, ({DateTime date, int? excludingDeliveryId})>((ref, params) {
  ref.watch(milkDeliveriesListProvider);
  return ref
      .watch(laitServiceProvider)
      .availableMilkOn(date: params.date, excludingDeliveryId: params.excludingDeliveryId);
});
