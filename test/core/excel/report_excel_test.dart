import 'package:etahadi/core/excel/report_excel.dart';
import 'package:excel/excel.dart' as xl;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildReportExcel', () {
    test('produces a readable workbook with headers, rows and totals', () {
      final bytes = buildReportExcel(
        title: 'Ventes',
        headers: const ['Date', 'Client', 'Total TTC'],
        rows: const [
          ['01/05/2026', 'Ferme El Baraka', '3 200,00 DA'],
          ['02/05/2026', 'Boucherie Ennour', '1 500,00 DA'],
        ],
        totalsRow: const ['', 'TOTAL', '4 700,00 DA'],
      );
      expect(bytes, isNotEmpty);

      final workbook = xl.Excel.decodeBytes(bytes);
      final sheet = workbook.tables[workbook.getDefaultSheet()]!;
      expect(sheet.maxRows, 4); // header + 2 rows + totals
      expect(sheet.rows[0][0]?.value.toString(), 'Date');
      expect(sheet.rows[1][1]?.value.toString(), 'Ferme El Baraka');
      expect(sheet.rows[3][1]?.value.toString(), 'TOTAL');
    });

    test('works without a totals row', () {
      final bytes = buildReportExcel(
        title: 'Stock',
        headers: const ['Date', 'Produit'],
        rows: const [],
      );
      final workbook = xl.Excel.decodeBytes(bytes);
      final sheet = workbook.tables[workbook.getDefaultSheet()]!;
      expect(sheet.maxRows, 1); // header only
    });

    test('truncates a sheet name longer than the 31-character Excel limit', () {
      final bytes = buildReportExcel(
        title: 'Un titre de rapport beaucoup trop long pour une feuille Excel',
        headers: const ['A'],
        rows: const [],
      );
      final workbook = xl.Excel.decodeBytes(bytes);
      expect(workbook.getDefaultSheet()!.length, lessThanOrEqualTo(31));
    });
  });
}
