import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/calculations/document_totals.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import 'achat_line_draft.dart';

/// One editable (or read-only) line of a Bon d'entrée: product, quantity,
/// unit price, TVA rate, and the computed line total.
class AchatLineEditor extends ConsumerWidget {
  const AchatLineEditor({
    super.key,
    required this.draft,
    required this.produits,
    required this.editable,
    required this.onChanged,
    required this.onRemove,
  });

  final AchatLineDraft draft;
  final List<Produit> produits;
  final bool editable;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalHt = computeLineTotalHt(draft.quantite, draft.prixUnitaire);
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: SearchableDropdownField<Produit>(
              items: produits,
              itemLabel: (p) => p.designation,
              value: findProduit(produits, draft.produitId),
              enabled: editable,
              decoration: InputDecoration(labelText: strings.achatsLineProduit, isDense: true),
              matcher: (p, q) => p.designation.toLowerCase().contains(q) || p.code.toLowerCase().contains(q),
              onChanged: (p) => _onProduitSelected(p?.id),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            child: TextFormField(
              controller: draft.quantiteController,
              enabled: editable,
              decoration: InputDecoration(labelText: strings.achatsLineQte, isDense: true),
              keyboardType: TextInputType.number,
              onChanged: (_) => onChanged(),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            child: TextFormField(
              controller: draft.prixUnitaireController,
              enabled: editable,
              decoration: InputDecoration(labelText: strings.achatsLinePrix, isDense: true),
              keyboardType: TextInputType.number,
              onChanged: (_) => onChanged(),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            child: TextFormField(
              controller: draft.tvaController,
              enabled: editable,
              decoration: InputDecoration(labelText: strings.achatsLineTva, isDense: true),
              keyboardType: TextInputType.number,
              onChanged: (_) => onChanged(),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          SizedBox(
            width: 110,
            child: Text(
              _amountFormat.format(totalHt),
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            width: 40,
            child: editable
                ? IconButton(icon: const Icon(Icons.close, size: 18), onPressed: onRemove)
                : null,
          ),
        ],
      ),
    );
  }

  void _onProduitSelected(int? id) {
    draft.produitId = id;
    final produit = findProduit(produits, id);
    if (produit != null && draft.prixUnitaireController.text.trim().isEmpty) {
      draft.prixUnitaireController.text = produit.prixAchat.toString();
      draft.tvaController.text = (produit.tvaRate * 100).toString();
    }
    onChanged();
  }
}
