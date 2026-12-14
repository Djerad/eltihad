/// Pure document-total math (see CLAUDE.md rule 7: every amount is stored
/// as integer centimes, never a double). Shared by any feature that writes
/// `documents`/`document_lines` rows (achats now, ventes later).
library;

/// One line of a document, reduced to what the calculation needs.
/// `prixUnitaire` is centimes; `tvaRate` is a fraction (0.19 for 19%).
class DocumentLineAmount {
  const DocumentLineAmount({
    required this.quantite,
    required this.prixUnitaire,
    required this.tvaRate,
  });

  final double quantite;
  final int prixUnitaire;
  final double tvaRate;
}

class DocumentTotals {
  const DocumentTotals({required this.totalHt, required this.totalTva, required this.totalTtc});

  final int totalHt;
  final int totalTva;
  final int totalTtc;
}

/// A single line's HT total, rounded to the nearest centime.
int computeLineTotalHt(double quantite, int prixUnitaire) => (quantite * prixUnitaire).round();

/// Sums every line into HT / TVA / TTC. Rounding is done per line (each
/// line's TVA is rounded on its own) rather than on the grand total, so the
/// printed total always matches the sum of the printed lines.
DocumentTotals computeDocumentTotals(List<DocumentLineAmount> lines) {
  var totalHt = 0;
  var totalTva = 0;
  for (final line in lines) {
    final lineHt = computeLineTotalHt(line.quantite, line.prixUnitaire);
    totalHt += lineHt;
    totalTva += (lineHt * line.tvaRate).round();
  }
  return DocumentTotals(totalHt: totalHt, totalTva: totalTva, totalTtc: totalHt + totalTva);
}
