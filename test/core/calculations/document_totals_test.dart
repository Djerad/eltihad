import 'package:etahadi/core/calculations/document_totals.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeLineTotalHt', () {
    test('multiplies quantity by unit price and rounds to the nearest dinar', () {
      expect(computeLineTotalHt(2.5, 2800), 7000);
    });
  });

  group('computeDocumentTotals', () {
    test('sums HT and TVA across lines and adds them for TTC', () {
      final totals = computeDocumentTotals(const [
        DocumentLineAmount(quantite: 10, prixUnitaire: 2800, tvaRate: 0.19),
        DocumentLineAmount(quantite: 2, prixUnitaire: 4500, tvaRate: 0.19),
      ]);

      // Line 1: HT 28 000, TVA 5 320. Line 2: HT 9 000, TVA 1 710.
      expect(totals.totalHt, 37000);
      expect(totals.totalTva, 7030);
      expect(totals.totalTtc, 44030);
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
