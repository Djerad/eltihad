import 'package:drift/drift.dart';

import 'eleveurs.dart';
import 'lait.dart';
import 'users.dart';

/// One generated CPA bank-transfer file for a milk-payment period
/// (schema v2). Generating a file is NOT proof of payment (see
/// CLAUDE.md-style rule added for this feature) — only an explicit
/// `CONFIRMED` transition causes the underlying milk statements to be
/// marked paid (via the existing `LaitService.recordPayment`).
///
/// `statut`: GENERATED / DOWNLOADED / SUBMITTED / CONFIRMED / REJECTED.
class BankTransferExports extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Human-readable export reference, e.g. "VIR-2026-03-0001".
  TextColumn get reference => text().unique()();

  DateTimeColumn get periodStart => dateTime()();

  DateTimeColumn get periodEnd => dateTime()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  IntColumn get createdBy => integer().references(Users, #id)();

  /// 'CSV' or 'TXT' (provisional formats — see
  /// `core/exporters/bank_transfer_exporter.dart`; the official CPA EDI
  /// adapter will add its own value here once provided).
  TextColumn get format => text()();

  IntColumn get beneficiaryCount => integer()();

  /// Total transfer amount, centimes.
  IntColumn get totalAmount => integer()();

  TextColumn get statut => text().withDefault(const Constant('GENERATED'))();
}

/// One beneficiary line in a given export: a snapshot of the name, RIB
/// and amount *at export time* (rule 4-style: historical exports must not
/// change if the breeder's RIB is edited afterwards), plus the link back
/// to the source statement so a statement already included in a
/// non-REJECTED export is never exported twice.
class BankTransferExportLines extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get exportId => integer().references(BankTransferExports, #id)();

  IntColumn get eleveurId => integer().references(Eleveurs, #id)();

  IntColumn get statementId => integer().references(MilkStatements, #id)();

  TextColumn get beneficiaireNom => text()();

  TextColumn get rib => text()();

  IntColumn get montant => integer()();
}
