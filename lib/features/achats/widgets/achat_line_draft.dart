import 'package:flutter/widgets.dart';

import '../../../database/app_database.dart';

/// Mutable, UI-only draft of one Bon d'entrée line, backed by text
/// controllers so [AchatLineEditor] fields keep their cursor/focus across
/// rebuilds. Converted to an [AchatLineInput] only at submit time.
class AchatLineDraft {
  AchatLineDraft({this.produitId, double quantite = 1, int? prixUnitaire, double? tvaRate})
      : quantiteController = TextEditingController(text: _trimZero(quantite)),
        prixUnitaireController =
            TextEditingController(text: prixUnitaire == null ? '' : _trimZero(prixUnitaire / 100)),
        tvaController = TextEditingController(text: tvaRate == null ? '' : _trimZero(tvaRate * 100));

  factory AchatLineDraft.fromLine(DocumentLine line) => AchatLineDraft(
        produitId: line.produitId,
        quantite: line.quantite,
        prixUnitaire: line.prixUnitaire,
        tvaRate: line.tvaRate,
      );

  int? produitId;
  final TextEditingController quantiteController;
  final TextEditingController prixUnitaireController;
  final TextEditingController tvaController;

  double get quantite => double.tryParse(quantiteController.text.trim().replaceAll(',', '.')) ?? 0;

  int get prixUnitaire =>
      ((double.tryParse(prixUnitaireController.text.trim().replaceAll(',', '.')) ?? 0) * 100).round();

  double get tvaRate => (double.tryParse(tvaController.text.trim().replaceAll(',', '.')) ?? 0) / 100;

  void dispose() {
    quantiteController.dispose();
    prixUnitaireController.dispose();
    tvaController.dispose();
  }

  static String _trimZero(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toString();
}

/// Finds [id] in [produits], or null if it was deleted/not selected yet.
Produit? findProduit(List<Produit> produits, int? id) {
  if (id == null) return null;
  for (final p in produits) {
    if (p.id == id) return p;
  }
  return null;
}
