import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calculations/bank_transfer_eligibility.dart';
import '../../database/database_providers.dart';
import '../lait/lait_providers.dart';
import 'bank_transfer_service.dart';

final bankTransferServiceProvider =
    Provider<BankTransferService>((ref) => BankTransferService(ref.watch(databaseProvider)));

final bankTransferExportsListProvider =
    StreamProvider<List<BankTransferExportSummary>>((ref) => ref.watch(bankTransferServiceProvider).watchExports());

/// Eligibility report for one period. `computeEligibility` reads both
/// `milk_statements` (a statement's net can change — generated, deleted,
/// re-generated for a cleaned-up period) and the export history (which
/// statements already went out), but is a plain one-shot `Future`, not a
/// Drift `.watch()` — so without explicitly watching both lists here, this
/// would only ever recompute when the period itself changes, showing a
/// stale eligibility table until a manual refresh (same pitfall as the
/// Stock reactivity bug fixed earlier: a snapshot read needs something
/// reactive to depend on, or it never re-runs on its own).
final bankTransferEligibilityProvider =
    FutureProvider.family<List<BeneficiaryEligibility>, ({DateTime start, DateTime end})>(
  (ref, period) {
    ref.watch(milkStatementsListProvider);
    ref.watch(bankTransferExportsListProvider);
    return ref.watch(bankTransferServiceProvider).computeEligibility(periodStart: period.start, periodEnd: period.end);
  },
);

final bankTransferExportDetailProvider = FutureProvider.family<BankTransferExportDetail, int>(
  (ref, exportId) => ref.watch(bankTransferServiceProvider).loadExportDetail(exportId),
);
