import 'package:etahadi/core/calculations/document_totals.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeLineTotalHt', () {
    test('multiplies quantity by unit price and rounds to the centime', () {
      expect(computeLineTotalHt(2.5, 280000), 700000);
    });
  });

  group('computeDocumentTotals', () {
    test('sums HT and TVA across lines and adds them for TTC', () {
      final totals = computeDocumentTotals(const [
        DocumentLineAmount(quantite: 10, prixUnitaire: 280000, tvaRate: 0.19),
        DocumentLineAmount(quantite: 2, prixUnitaire: 450000, tvaRate: 0.19),
      ]);

      // Line 1: HT 2 800 000, TVA 532 000. Line 2: HT 900 000, TVA 171 000.
      expect(totals.totalHt, 3700000);
      expect(totals.totalTva, 703000);
      expect(totals.totalTtc, 4403000);
    });

    test('returns zero totals for an empty line list', () {
      final totals = computeDocumentTotals(const []);
      expect(totals.totalHt, 0);
      expect(totals.totalTva, 0);
      expect(totals.totalTtc, 0);
    });

    test('rounds each line independently so the total matches the printed lines', () {
      final totals = computeDocumentTotals(const [
        DocumentLineAmount(quantite: 1, prixUnitaire: 1, tvaRate: 0.19),
        DocumentLineAmount(quantite: 1, prixUnitaire: 1, tvaRate: 0.19),
      ]);
      // Each line's TVA rounds 0.19 -> 0 independently; summing after
      // rounding keeps totalTva == 0 instead of rounding 0.38 -> 1.
      expect(totals.totalTva, 0);
    });
  });
}
