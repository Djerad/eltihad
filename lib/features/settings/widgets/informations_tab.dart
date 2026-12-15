import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/responsive_form_grid.dart';
import '../../../database/settings_keys.dart';
import '../settings_providers.dart';

/// Cooperative identity shown on invoices/tickets later: name, address,
/// NIF, NIS, N° Article, RIB CPA, phone (see CLAUDE.md Phase 1); and the
/// app-wide language switch (fr/ar) — see CLAUDE.md note: the printed
/// Facture/Bon de livraison/Avoir stay French regardless of this setting.
class InformationsTab extends ConsumerStatefulWidget {
  const InformationsTab({super.key});

  @override
  ConsumerState<InformationsTab> createState() => _InformationsTabState();
}

class _InformationsTabState extends ConsumerState<InformationsTab> {
  final _controllers = {for (final key in SettingsKeys.all) key: TextEditingController()};
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _loadIfNeeded(Map<String, String> values) {
    if (_loaded) return;
    for (final key in SettingsKeys.all) {
      _controllers[key]!.text = values[key] ?? '';
    }
    // These two were migrated from centime storage and may still hold a
    // decimal string like "45.0" — show the clean whole-DA value.
    for (final key in [SettingsKeys.prixLaitBase, SettingsKeys.prixLaitSubventionne]) {
      final raw = _controllers[key]!.text;
      if (raw.isNotEmpty) {
        _controllers[key]!.text = (double.tryParse(raw) ?? 0).round().toString();
      }
    }
    _loaded = true;
  }

  Future<void> _save() async {
    final strings = ref.read(appStringsProvider);
    setState(() => _saving = true);
    try {
      await ref.read(settingsServiceProvider).saveSettings({
        for (final key in SettingsKeys.all) key: _controllers[key]!.text.trim(),
      });
      if (mounted) showSuccessSnackbar(context, strings.settingsInfoSaved);
    } catch (_) {
      if (mounted) showErrorSnackbar(context, strings.errorSaving);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _setLanguage(String language) async {
    final strings = ref.read(appStringsProvider);
    await ref.read(settingsServiceProvider).saveSettings({SettingsKeys.language: language});
    if (mounted) showSuccessSnackbar(context, strings.languageSaved);
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsMapProvider);
    final strings = ref.watch(appStringsProvider);
    final isAr = ref.watch(isArabicProvider);

    return settingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(strings.errorLabel(error))),
      data: (values) {
        _loadIfNeeded(values);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.languageSectionTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppTheme.spaceSm),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'fr', label: Text(strings.languageFrench)),
                  ButtonSegment(value: 'ar', label: Text(strings.languageArabic)),
                ],
                selected: {isAr ? 'ar' : 'fr'},
                onSelectionChanged: (selection) => _setLanguage(selection.first),
              ),
              const SizedBox(height: AppTheme.spaceSm),
              Text(
                strings.languageInvoiceNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: AppTheme.spaceLg),
              const Divider(),
              const SizedBox(height: AppTheme.spaceLg),
              ResponsiveFormGrid(
                children: [
                  _field(SettingsKeys.nom, strings.settingsFieldNom),
                  _field(SettingsKeys.telephone, strings.settingsFieldTelephone),
                  ResponsiveFormGrid.fullWidth(_field(SettingsKeys.adresse, strings.settingsFieldAdresse)),
                  _field(SettingsKeys.nif, strings.settingsFieldNif),
                  _field(SettingsKeys.nis, strings.settingsFieldNis),
                  _field(SettingsKeys.article, strings.settingsFieldArticle),
                  _field(SettingsKeys.ribCpa, strings.settingsFieldRibCpa),
                ],
              ),
              const SizedBox(height: AppTheme.spaceLg),
              const Divider(),
              const SizedBox(height: AppTheme.spaceLg),
              Text(strings.settingsSectionMilkPrices, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppTheme.spaceSm),
              ResponsiveFormGrid(
                children: [
                  _field(
                    SettingsKeys.prixLaitBase,
                    strings.settingsFieldPrixLaitBase,
                    keyboardType: TextInputType.number,
                  ),
                  _field(
                    SettingsKeys.prixLaitSubventionne,
                    strings.settingsFieldPrixLaitSubventionne,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceLg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(strings.save),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _field(String key, String label, {TextInputType? keyboardType}) {
    return TextField(
      controller: _controllers[key],
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label),
    );
  }
}
