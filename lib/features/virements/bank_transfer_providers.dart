import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calculations/bank_transfer_eligibility.dart';
import '../../database/database_providers.dart';
import 'bank_transfer_service.dart';

final bankTransferServiceProvider =
    Provider<BankTransferService>((ref) => BankTransferService(ref.watch(databaseProvider)));

final bankTransferExportsListProvider =
    StreamProvider<List<BankTransferExportSummary>>((ref) => ref.watch(bankTransferServiceProvider).watchExports());

/// Eligibility report for one period. Re-run with `ref.invalidate` after
/// generating an export so the just-exported statements show up as
/// "already exported" immediately.
final bankTransferEligibilityProvider =
    FutureProvider.family<List<BeneficiaryEligibility>, ({DateTime start, DateTime end})>(
  (ref, period) => ref.watch(bankTransferServiceProvider).computeEligibility(periodStart: period.start, periodEnd: period.end),
);

final bankTransferExportDetailProvider = FutureProvider.family<BankTransferExportDetail, int>(
  (ref, exportId) => ref.watch(bankTransferServiceProvider).loadExportDetail(exportId),
);
