// Smoke test: the generic report PDF (font asset loading + layout) must
// not throw and must produce a real PDF, with or without a totals row.

import 'package:etahadi/core/pdf/report_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('buildReportPdf produces a non-empty PDF with a totals row', () async {
    final bytes = await buildReportPdf(
      title: 'Ventes',
      periodLabel: 'Du 01/05/2026 au 31/05/2026',
      headers: const ['Date', 'Client', 'Total TTC'],
      rows: const [
        ['01/05/2026', 'Ferme El Baraka', '3 200,00 DA'],
        ['02/05/2026', 'Boucherie Ennour', '1 500,00 DA'],
      ],
      totalsRow: const ['', 'TOTAL', '4 700,00 DA'],
    );
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('buildReportPdf handles an empty report with no totals row', () async {
    final bytes = await buildReportPdf(
      title: 'Stock',
      periodLabel: 'Du 01/05/2026 au 31/05/2026',
      headers: const ['Date', 'Produit', 'Type', 'Quantité', 'Note'],
      rows: const [],
    );
    expect(bytes, isNotEmpty);
  });
}
