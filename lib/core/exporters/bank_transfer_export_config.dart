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
    this.amountAsRawInteger = false,
    this.includeHeaderRow = true,
    this.encoding = utf8,
  });

  /// Order in which [BankTransferField]s are written on each line.
  final List<BankTransferField> fieldOrder;

  final String fieldSeparator;
  final String lineEnding;

  /// Used to render the amount as `<dinars><separator>00` — amounts are
  /// whole dinars (rule 7), so the fractional part is always zero, but
  /// some bank EDI formats still expect a 2-decimal field structurally.
  /// Ignored when [amountAsRawInteger] is true.
  final String decimalSeparator;

  /// Some EDI formats want the amount as a plain integer (no decimal
  /// separator at all) instead of a formatted "whole,00" value.
  final bool amountAsRawInteger;

  final bool includeHeaderRow;

  final Encoding encoding;
}
