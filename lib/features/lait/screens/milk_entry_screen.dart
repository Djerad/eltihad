import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/app_database.dart';
import '../../../database/settings_keys.dart';
import '../../eleveurs/eleveurs_providers.dart';
import '../../settings/settings_providers.dart';
import '../lait_providers.dart';
import '../widgets/milk_entry_row.dart';

/// Settings prices are free-text and may be a plain integer ("45") or,
/// for a value migrated from the old centimes storage, a decimal string
/// like "45.0" — `int.tryParse` rejects the latter and silently falls
/// back to 0, which is the bug behind prices showing as "0 DA".
int _parsePrice(String? raw) => (double.tryParse(raw ?? '') ?? 0).round();

/// Fast keyboard entry for many breeders per day (CLAUDE.md Phase 4):
/// one date, one row per active breeder, Enter moves to the next field.
class MilkEntryScreen extends ConsumerStatefulWidget {
  const MilkEntryScreen({super.key});

  @override
  ConsumerState<MilkEntryScreen> createState() => _MilkEntryScreenState();
}

class _MilkEntryScreenState extends ConsumerState<MilkEntryScreen> {
  DateTime _date = DateTime.now();
  DateTime? _loadedForDate;
  final Map<int, MilkEntryRowState> _rows = {};
  bool _saving = false;

  DateTime get _day => DateTime(_date.year, _date.month, _date.day);

  double get _totalDuJour {
    var total = 0.0;
    for (final row in _rows.values) {
      total += double.tryParse(row.matinController.text.trim().replaceAll(',', '.')) ?? 0;
      total += double.tryParse(row.soirController.text.trim().replaceAll(',', '.')) ?? 0;
    }
    return total;
  }

  @override
  void dispose() {
    for (final row in _rows.values) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (picked != null) {
      setState(() {
        _date = picked;
        _loadedForDate = null;
      });
    }
  }

  void _ensureRows(List<Eleveur> eleveurs, List<MilkCollection> existing, int prixBase) {
    if (_loadedForDate == _day) return;
    for (final row in _rows.values) {
      row.dispose();
    }
    _rows.clear();
    for (final eleveur in eleveurs) {
      final match = existing.where((c) => c.eleveurId == eleveur.id).firstOrNull;
      _rows[eleveur.id] = MilkEntryRowState(existing: match, prixBase: prixBase);
    }
    _loadedForDate = _day;
  }

  Future<void> _save(List<Eleveur> eleveurs, int prixBase, int prixSubventionne) async {
    setState(() => _saving = true);
    try {
      final entries = [
        for (final eleveur in eleveurs)
          _rows[eleveur.id]!.toInput(
            eleveurId: eleveur.id,
            prixUnitaire: _rows[eleveur.id]!.subventionne ? prixSubventionne : prixBase,
          ),
      ];
      await ref.read(laitServiceProvider).saveDailyEntries(date: _day, entries: entries);
      if (mounted) showSuccessSnackbar(context, ref.read(appStringsProvider).laitEntrySaved);
    } catch (_) {
      if (mounted) showErrorSnackbar(context, ref.read(appStringsProvider).errorSaving);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eleveursAsync = ref.watch(eleveursListProvider);
    final collectionsAsync = ref.watch(milkCollectionsForDateProvider(_day));
    final settingsAsync = ref.watch(settingsMapProvider);
    final strings = ref.watch(appStringsProvider);

    if (!eleveursAsync.hasValue || !collectionsAsync.hasValue || !settingsAsync.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    final eleveurs = eleveursAsync.value!.where((e) => e.active).toList();
    final prixBase = _parsePrice(settingsAsync.value![SettingsKeys.prixLaitBase]);
    final prixSubventionne = _parsePrice(settingsAsync.value![SettingsKeys.prixLaitSubventionne]);
    _ensureRows(eleveurs, collectionsAsync.value!, prixBase);

    final compact = Responsive.isCompact(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppTheme.spaceMd,
          runSpacing: AppTheme.spaceSm,
          children: [
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 16, color: AppTheme.primaryGreen),
                    const SizedBox(width: AppTheme.spaceSm),
                    Text(
                      DateFormat('EEEE dd/MM/yyyy', 'fr_FR').format(_date),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            _PriceBadge(label: strings.laitPriceBase, value: prixBase),
            _PriceBadge(label: strings.laitPriceSubventionne, value: prixSubventionne, color: const Color(0xFFB8860B)),
            _TotalLitresBadge(label: strings.laitTotalDuJour, litres: _totalDuJour),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                strings.laitActiveEleveursCount(eleveurs.length),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade700),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        if (eleveurs.isEmpty)
          Expanded(child: Center(child: Text(strings.laitNoActiveEleveur)))
        else
          Expanded(
            child: Card(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                itemCount: eleveurs.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final eleveur = eleveurs[index];
                  return MilkEntryRow(
                    eleveur: eleveur,
                    row: _rows[eleveur.id]!,
                    onChanged: () => setState(() {}),
                  );
                },
              ),
            ),
          ),
        const SizedBox(height: AppTheme.spaceMd),
        Align(
          alignment: compact ? Alignment.center : AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            onPressed: _saving ? null : () => _save(eleveurs, prixBase, prixSubventionne),
            icon: _saving
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_outlined),
            label: Text(strings.save),
          ),
        ),
      ],
    );
  }
}

/// Live running total of the day's entries (morning + evening, every
/// breeder), so staff can check it against the paper tally before saving.
class _TotalLitresBadge extends StatelessWidget {
  const _TotalLitresBadge({required this.label, required this.litres});

  final String label;
  final double litres;

  @override
  Widget build(BuildContext context) {
    final qtyFormat = NumberFormat.decimalPattern('fr_FR');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: TextStyle(color: AppTheme.primaryGreen.withValues(alpha: 0.85), fontSize: 12),
            ),
            TextSpan(
              text: '${qtyFormat.format(litres)} L',
              style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small pill showing a per-liter price, used for the base/subsidized rates
/// so they read as a glance-able badge instead of a plain line of text.
class _PriceBadge extends StatelessWidget {
  const _PriceBadge({required this.label, required this.value, this.color = AppTheme.primaryGreen});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$label : ', style: TextStyle(color: color.withValues(alpha: 0.85), fontSize: 12)),
            TextSpan(
              text: '$value DA/L',
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
