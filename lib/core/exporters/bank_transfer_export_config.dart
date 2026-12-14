import 'dart:convert';

/// A field that can appear in a bank transfer file row, in whatever
/// [BankTransferExportConfig.fieldOrder] the bank expects.
enum BankTransferField { beneficiaryName, rib, amount }

/// Every byte-level detail of a bank transfer file that a bank's format
/// might dictate, gathered in one place so swapping in the official CPA
/// EDI specification (once the client provides it) means adjusting this
/// configuration — or adding one new exporter implementing
/// [BankTransferExporterStrategy] — never touching the payment
/// calculation or eligibility logic.
class BankTransferExportConfig {
  const BankTransferExportConfig({
    this.fieldOrder = const [BankTransferField.beneficiaryName, BankTransferField.rib, BankTransferField.amount],
    this.fieldSeparator = ';',
    this.lineEnding = '\n',
    this.decimalSeparator = ',',
    this.amountAsRawCentimes = false,
    this.includeHeaderRow = true,
    this.encoding = utf8,
  });

  /// Order in which [BankTransferField]s are written on each line.
  final List<BankTransferField> fieldOrder;

  final String fieldSeparator;
  final String lineEnding;

  /// Used to render the amount as `<units><separator><centimes>` (e.g.
  /// "1234,56"). Ignored when [amountAsRawCentimes] is true.
  final String decimalSeparator;

  /// Some EDI formats want the amount as a plain integer in centimes
  /// (no decimal separator at all) instead of a formatted decimal value.
  final bool amountAsRawCentimes;

  final bool includeHeaderRow;

  final Encoding encoding;
}
