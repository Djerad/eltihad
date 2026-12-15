import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../database/app_database.dart';
import '../lait_service.dart';

/// Holds the text controllers for one breeder's row in the fast daily
/// entry grid, so they survive rebuilds while the date stays the same.
class MilkEntryRowState {
  MilkEntryRowState({MilkCollection? existing, required int prixBase})
      : matinController = TextEditingController(text: _trim(existing?.litresMatin)),
        soirController = TextEditingController(text: _trim(existing?.litresSoir)),
        densiteController = TextEditingController(text: _trim(existing?.densite)),
        subventionne = existing != null && existing.prixUnitaire != prixBase;

  final TextEditingController matinController;
  final TextEditingController soirController;
  final TextEditingController densiteController;
  bool subventionne;

  MilkEntryInput toInput({required int eleveurId, required int prixUnitaire}) => MilkEntryInput(
        eleveurId: eleveurId,
        litresMatin: double.tryParse(matinController.text.trim().replaceAll(',', '.')),
        litresSoir: double.tryParse(soirController.text.trim().replaceAll(',', '.')),
        densite: double.tryParse(densiteController.text.trim().replaceAll(',', '.')),
        prixUnitaire: prixUnitaire,
      );

  void dispose() {
    matinController.dispose();
    soirController.dispose();
    densiteController.dispose();
  }

  static String _trim(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble() ? value.toInt().toString() : value.toString();
  }
}

/// One breeder's row: morning/evening liters, optional density, and a
/// base/subsidized price toggle (CLAUDE.md Phase 4).
class MilkEntryRow extends ConsumerWidget {
  const MilkEntryRow({super.key, required this.eleveur, required this.row, required this.onChanged});

  final Eleveur eleveur;
  final MilkEntryRowState row;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = Responsive.isCompact(context);
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSm),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              '${eleveur.code} — ${eleveur.nom} ${eleveur.prenom ?? ''}',
              style: const TextStyle(fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            child: TextFormField(
              controller: row.matinController,
              decoration: InputDecoration(labelText: strings.laitFieldMatin, isDense: true),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              onChanged: (_) => onChanged(),
              onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            child: TextFormField(
              controller: row.soirController,
              decoration: InputDecoration(labelText: strings.laitFieldSoir, isDense: true),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              onChanged: (_) => onChanged(),
              onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: AppTheme.spaceSm),
            Expanded(
              child: TextFormField(
                controller: row.densiteController,
                decoration: InputDecoration(labelText: strings.laitFieldDensite, isDense: true),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
              ),
            ),
          ],
          const SizedBox(width: AppTheme.spaceSm),
          SizedBox(
            width: compact ? 84 : 110,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(strings.laitFieldSubv, style: const TextStyle(fontSize: 12)),
              value: row.subventionne,
              onChanged: (value) {
                row.subventionne = value ?? false;
                onChanged();
              },
            ),
          ),
        ],
      ),
    );
  }
}
