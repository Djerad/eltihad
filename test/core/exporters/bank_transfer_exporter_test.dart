import 'dart:convert';

import 'package:etahadi/core/exporters/bank_transfer_export_config.dart';
import 'package:etahadi/core/exporters/bank_transfer_exporter.dart';
import 'package:etahadi/core/exporters/bank_transfer_line.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lines = [
    BankTransferLine(beneficiaryName: 'Bentaleb Ahmed', rib: '00123456789012345678', amountCentimes: 123456),
    BankTransferLine(beneficiaryName: 'Cherif Mohamed', rib: '00000000001234567890', amountCentimes: 50000),
  ];

  group('CsvBankTransferExporter', () {
    test('writes a header, one row per beneficiary, and preserves RIB leading zeros', () {
      final csv = utf8.decode(const CsvBankTransferExporter().build(lines, const BankTransferExportConfig()));
      final rows = csv.trim().split('\n');

      expect(rows, hasLength(3)); // header + 2 beneficiaries
      expect(rows[0], 'Beneficiaire;RIB;Montant');
      expect(rows[1], 'Bentaleb Ahmed;00123456789012345678;1234,56');
      expect(rows[2], 'Cherif Mohamed;00000000001234567890;500,00');
    });

    test('formats the raw centimes amount as an integer when configured', () {
      final csv = utf8.decode(
        const CsvBankTransferExporter().build(lines, const BankTransferExportConfig(amountAsRawCentimes: true)),
      );
      expect(csv, contains(';123456'));
      expect(csv, contains(';50000'));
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
      expect(firstRow, '00123456789012345678|1234.56|Bentaleb Ahmed');
    });

    test('escapes a beneficiary name containing the field separator', () {
      const withComma = [BankTransferLine(beneficiaryName: 'Nom, Avec Virgule', rib: '00000000000000000001', amountCentimes: 100)];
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
