import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/next_code.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../../settings/settings_providers.dart';
import '../produits_providers.dart';

/// Create/edit a product. Purchase/sale prices are whole dinars (CLAUDE.md
/// rule 7); the TVA rate is entered as a percentage (e.g. 19 -> 0.19).
class ProduitFormDialog extends ConsumerStatefulWidget {
  const ProduitFormDialog({super.key, this.produit});

  final Produit? produit;

  @override
  ConsumerState<ProduitFormDialog> createState() => _ProduitFormDialogState();
}

class _ProduitFormDialogState extends ConsumerState<ProduitFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _designationController;
  late final TextEditingController _prixAchatController;
  late final TextEditingController _prixVenteController;
  late final TextEditingController _tvaController;
  late final TextEditingController _stockInitialController;
  late final TextEditingController _stockMinController;
  String? _unite;
  late bool _active;
  bool _saving = false;

  bool get _isEditing => widget.produit != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produit;
    _codeController = TextEditingController(text: p?.code ?? '');
    _designationController = TextEditingController(text: p?.designation ?? '');
    _prixAchatController = TextEditingController(text: p == null ? '' : p.prixAchat.toString());
    _prixVenteController = TextEditingController(text: p == null ? '' : p.prixVente.toString());
    _tvaController = TextEditingController(text: p == null ? '19' : (p.tvaRate * 100).toString());
    _stockInitialController = TextEditingController(text: p == null ? '0' : p.stockInitial.toString());
    _stockMinController = TextEditingController(text: p == null ? '0' : p.stockMin.toString());
    _unite = p?.unite;
    _active = p?.active ?? true;

    if (!_isEditing) {
      final existingCodes = ref.read(produitsListProvider).valueOrNull?.map((x) => x.code) ?? const [];
      _codeController.text = nextSequentialCode(existingCodes, 'PRD-');
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _designationController.dispose();
    _prixAchatController.dispose();
    _prixVenteController.dispose();
    _tvaController.dispose();
    _stockInitialController.dispose();
    _stockMinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    final prixAchat = _parse(_prixAchatController.text).round();
    final prixVente = _parse(_prixVenteController.text).round();
    final tvaRate = _parse(_tvaController.text) / 100;
    final stockInitial = _parse(_stockInitialController.text);
    final stockMin = _parse(_stockMinController.text);
    final unite = _unite!;

    try {
      final service = ref.read(produitsServiceProvider);
      if (_isEditing) {
        await service.update(
          actingUser: actingUser,
          produit: widget.produit!.copyWith(
            code: _codeController.text.trim(),
            designation: _designationController.text.trim(),
            unite: unite,
            prixAchat: prixAchat,
            prixVente: prixVente,
            tvaRate: tvaRate,
            stockInitial: stockInitial,
            stockMin: stockMin,
            active: _active,
          ),
        );
      } else {
        await service.create(
          actingUser: actingUser,
          code: _codeController.text,
          designation: _designationController.text,
          unite: unite,
          prixAchat: prixAchat,
          prixVente: prixVente,
          tvaRate: tvaRate,
          stockInitial: stockInitial,
          stockMin: stockMin,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      final message = e is StateError ? e.message : ref.read(appStringsProvider).genericError;
      if (mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  double _parse(String value) => double.parse(value.trim().replaceAll(',', '.'));

  String? _requiredAmount(String? v) {
    if (v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null) {
      return ref.read(appStringsProvider).produitsInvalidAmount;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final unites = ref.watch(produitUnitesListProvider).valueOrNull ?? const <ProduitUnite>[];
    if (_unite == null && unites.isNotEmpty) {
      _unite = unites.first.nom;
    }

    return AlertDialog(
      title: Text(_isEditing ? strings.produitsDialogEdit : strings.produitsDialogNew),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _codeController,
                        decoration: InputDecoration(labelText: strings.produitsColCode),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? strings.produitsCodeRequired : null,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _designationController,
                        decoration: InputDecoration(labelText: strings.produitsColDesignation),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? strings.produitsDesignationRequired : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: SearchableDropdownField<String>(
                        items: [for (final u in {_unite, ...unites.map((u) => u.nom)}) ?u],
                        itemLabel: strings.produitsUniteLabel,
                        value: _unite,
                        decoration: InputDecoration(labelText: strings.produitsColUnite),
                        onChanged: (value) => setState(() => _unite = value),
                        validator: (v) => v == null ? strings.produitsUniteRequired : null,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _tvaController,
                        decoration: InputDecoration(labelText: strings.produitsFieldTva, suffixText: '%'),
                        keyboardType: TextInputType.number,
                        validator: _requiredAmount,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _prixAchatController,
                        decoration: InputDecoration(labelText: strings.produitsFieldPrixAchat),
                        keyboardType: TextInputType.number,
                        validator: _requiredAmount,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _prixVenteController,
                        decoration: InputDecoration(labelText: strings.produitsFieldPrixVente),
                        keyboardType: TextInputType.number,
                        validator: _requiredAmount,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockInitialController,
                        decoration: InputDecoration(labelText: strings.produitsFieldStockInitial),
                        keyboardType: TextInputType.number,
                        validator: _requiredAmount,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _stockMinController,
                        decoration: InputDecoration(labelText: strings.produitsFieldStockMin),
                        keyboardType: TextInputType.number,
                        validator: _requiredAmount,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(strings.produitsStatusActive),
                  value: _active,
                  onChanged: (value) => setState(() => _active = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_isEditing ? strings.save : strings.add),
        ),
      ],
    );
  }
}
