import 'dart:typed_data';

import 'bank_transfer_export_config.dart';
import 'bank_transfer_line.dart';

/// A bank transfer file format adapter. [BankTransferService] only talks
/// to this interface, never to a concrete format — so adding the real
/// CPA EDI format later is a new class here, not a change to how
/// payments are calculated or validated.
abstract class BankTransferExporterStrategy {
  /// Stored on `BankTransferExports.format` ('CSV', 'TXT', ...).
  String get formatCode;

  String get fileExtension;

  Uint8List build(List<BankTransferLine> lines, BankTransferExportConfig config);
}

/// Shared delimited-row builder used by both provisional exporters below.
/// A fixed-width/binary CPA EDI adapter would likely not reuse this (its
/// row shape is unlikely to be a simple delimited line), but every field
/// that *is* configurable here (order, separator, decimals, header,
/// encoding) stays available to it via [BankTransferExportConfig].
Uint8List buildDelimitedBankTransferFile(List<BankTransferLine> lines, BankTransferExportConfig config) {
  final buffer = StringBuffer();

  if (config.includeHeaderRow) {
    buffer.write(config.fieldOrder.map(_headerLabel).join(config.fieldSeparator));
    buffer.write(config.lineEnding);
  }

  for (final line in lines) {
    buffer.write(config.fieldOrder.map((field) => _fieldValue(line, field, config)).join(config.fieldSeparator));
    buffer.write(config.lineEnding);
  }

  return Uint8List.fromList(config.encoding.encode(buffer.toString()));
}

String _headerLabel(BankTransferField field) => switch (field) {
      BankTransferField.beneficiaryName => 'Beneficiaire',
      BankTransferField.rib => 'RIB',
      BankTransferField.amount => 'Montant',
    };

String _fieldValue(BankTransferLine line, BankTransferField field, BankTransferExportConfig config) =>
    switch (field) {
      BankTransferField.beneficiaryName => _escapeField(line.beneficiaryName, config.fieldSeparator),
      BankTransferField.rib => line.rib,
      BankTransferField.amount => _formatAmount(line.amountCentimes, config),
    };

/// Wraps the value in double quotes (doubling any embedded quote) if it
/// contains the separator or a quote — CSV-style escaping, harmless for
/// a plain TXT separator too.
String _escapeField(String value, String separator) {
  if (!value.contains(separator) && !value.contains('"') && !value.contains('\n')) return value;
  return '"${value.replaceAll('"', '""')}"';
}

String _formatAmount(int centimes, BankTransferExportConfig config) {
  if (config.amountAsRawCentimes) return centimes.toString();
  final whole = centimes ~/ 100;
  final fraction = (centimes % 100).toString().padLeft(2, '0');
  return '$whole${config.decimalSeparator}$fraction';
}

/// Provisional CSV exporter (CLAUDE.md section 5: "implement a
/// provisional CSV exporter").
class CsvBankTransferExporter implements BankTransferExporterStrategy {
  const CsvBankTransferExporter();

  @override
  String get formatCode => 'CSV';

  @override
  String get fileExtension => 'csv';

  @override
  Uint8List build(List<BankTransferLine> lines, BankTransferExportConfig config) =>
      buildDelimitedBankTransferFile(lines, config);
}

/// Provisional, configurable TXT/EDI exporter — same row logic as the CSV
/// exporter, kept as a separate class so a caller can pick "CSV" or
/// "TXT" as the export format, and so the official CPA EDI adapter can
/// later replace just this class (or extend it) without touching
/// anything upstream.
class TxtBankTransferExporter implements BankTransferExporterStrategy {
  const TxtBankTransferExporter();

  @override
  String get formatCode => 'TXT';

  @override
  String get fileExtension => 'txt';

  @override
  Uint8List build(List<BankTransferLine> lines, BankTransferExportConfig config) =>
      buildDelimitedBankTransferFile(lines, config);
}
