import 'dart:convert';

import 'package:etahadi/core/exporters/bank_transfer_export_config.dart';
import 'package:etahadi/core/exporters/bank_transfer_exporter.dart';
import 'package:etahadi/core/exporters/bank_transfer_line.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lines = [
    BankTransferLine(beneficiaryName: 'Bentaleb Ahmed', rib: '00123456789012345678', montantDa: 1235),
    BankTransferLine(beneficiaryName: 'Cherif Mohamed', rib: '00000000001234567890', montantDa: 500),
  ];

  group('CsvBankTransferExporter', () {
    test('writes a header, one row per beneficiary, and preserves RIB leading zeros', () {
      final csv = utf8.decode(const CsvBankTransferExporter().build(lines, const BankTransferExportConfig()));
      final rows = csv.trim().split('\n');

      expect(rows, hasLength(3)); // header + 2 beneficiaries
      expect(rows[0], 'Beneficiaire;RIB;Montant');
      expect(rows[1], 'Bentaleb Ahmed;00123456789012345678;1235,00');
      expect(rows[2], 'Cherif Mohamed;00000000001234567890;500,00');
    });

    test('formats the whole-dinar amount as a plain integer when configured', () {
      final csv = utf8.decode(
        const CsvBankTransferExporter().build(lines, const BankTransferExportConfig(amountAsRawInteger: true)),
      );
      expect(csv, contains(';1235'));
      expect(csv, contains(';500'));
    });

    test('respects a custom field order, separator and decimal separator', () {
      final config = const BankTransferExportConfig(
        fieldOrder: [BankTransferField.rib, BankTransferField.amount, BankTransferField.beneficiaryName],
        fieldSeparator: '|',
        decimalSeparator: '.',
        includeHeaderRow: false,
      );
      final csv = utf8.decode(const CsvBankTransferExporter().build(lines, config));
      final firstRow = csv.trim().split('\n').first;
      expect(firstRow, '00123456789012345678|1235.00|Bentaleb Ahmed');
    });

    test('escapes a beneficiary name containing the field separator', () {
      const withComma = [BankTransferLine(beneficiaryName: 'Nom, Avec Virgule', rib: '00000000000000000001', montantDa: 1)];
      final csv = utf8.decode(
        const CsvBankTransferExporter().build(withComma, const BankTransferExportConfig(fieldSeparator: ',')),
      );
      expect(csv, contains('"Nom, Avec Virgule"'));
    });
  });

  group('TxtBankTransferExporter', () {
    test('produces the same row shape as CSV (format differs only by config/extension)', () {
      final txt = utf8.decode(const TxtBankTransferExporter().build(lines, const BankTransferExportConfig()));
      final csv = utf8.decode(const CsvBankTransferExporter().build(lines, const BankTransferExportConfig()));
      expect(txt, csv);
      expect(const TxtBankTransferExporter().fileExtension, 'txt');
      expect(const CsvBankTransferExporter().fileExtension, 'csv');
    });
  });
}
