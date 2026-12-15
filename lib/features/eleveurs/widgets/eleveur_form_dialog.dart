import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calculations/rib.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/next_code.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../eleveurs_providers.dart';

/// Create/edit a breeder.
class EleveurFormDialog extends ConsumerStatefulWidget {
  const EleveurFormDialog({super.key, this.eleveur});

  final Eleveur? eleveur;

  @override
  ConsumerState<EleveurFormDialog> createState() => _EleveurFormDialogState();
}

class _EleveurFormDialogState extends ConsumerState<EleveurFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nomController;
  late final TextEditingController _prenomController;
  late final TextEditingController _carteFellahController;
  late final TextEditingController _nifController;
  late final TextEditingController _articleController;
  late final TextEditingController _telephoneController;
  late final TextEditingController _adresseController;
  late final TextEditingController _ribController;
  String? _compteType;
  bool _saving = false;

  bool get _isEditing => widget.eleveur != null;

  @override
  void initState() {
    super.initState();
    final e = widget.eleveur;
    _codeController = TextEditingController(text: e?.code ?? '');
    _nomController = TextEditingController(text: e?.nom ?? '');
    _prenomController = TextEditingController(text: e?.prenom ?? '');
    _carteFellahController = TextEditingController(text: e?.carteFellah ?? '');
    _nifController = TextEditingController(text: e?.nif ?? '');
    _articleController = TextEditingController(text: e?.article ?? '');
    _telephoneController = TextEditingController(text: e?.telephone ?? '');
    _adresseController = TextEditingController(text: e?.adresse ?? '');
    _ribController = TextEditingController(text: e?.rib ?? '');
    _compteType = e?.compteType;

    if (!_isEditing) {
      final existingCodes = ref.read(eleveursListProvider).valueOrNull?.map((x) => x.code) ?? const [];
      _codeController.text = nextSequentialCode(existingCodes, 'ELV-');
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nomController.dispose();
    _prenomController.dispose();
    _carteFellahController.dispose();
    _nifController.dispose();
    _articleController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    _ribController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      final service = ref.read(eleveursServiceProvider);
      if (_isEditing) {
        await service.update(
          actingUser: actingUser,
          eleveur: widget.eleveur!.copyWith(
            code: _codeController.text.trim(),
            nom: _nomController.text.trim(),
            prenom: Value(_orNull(_prenomController.text)),
            carteFellah: Value(_orNull(_carteFellahController.text)),
            nif: Value(_orNull(_nifController.text)),
            article: Value(_orNull(_articleController.text)),
            telephone: Value(_orNull(_telephoneController.text)),
            adresse: Value(_orNull(_adresseController.text)),
            rib: Value(_orNull(_ribController.text)),
            compteType: Value(_orNull(_ribController.text) == null ? null : _compteType),
          ),
        );
      } else {
        await service.create(
          actingUser: actingUser,
          code: _codeController.text,
          nom: _nomController.text,
          prenom: _prenomController.text,
          carteFellah: _carteFellahController.text,
          nif: _nifController.text,
          article: _articleController.text,
          telephone: _telephoneController.text,
          adresse: _adresseController.text,
          rib: _ribController.text,
          compteType: _compteType,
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

  String? _orNull(String value) => value.trim().isEmpty ? null : value.trim();

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(_isEditing ? strings.eleveursEditTitle : strings.eleveursNewLabel),
      content: SizedBox(
        width: 480,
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
                        decoration: InputDecoration(labelText: strings.eleveursFieldCode),
                        validator: (v) => (v == null || v.trim().isEmpty) ? strings.eleveursCodeRequired : null,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _telephoneController,
                        decoration: InputDecoration(labelText: strings.eleveursFieldTelephone),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nomController,
                        decoration: InputDecoration(labelText: strings.eleveursFieldNom),
                        validator: (v) => (v == null || v.trim().isEmpty) ? strings.eleveursNomRequired : null,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _prenomController,
                        decoration: InputDecoration(labelText: strings.eleveursFieldPrenom),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                TextFormField(
                  controller: _adresseController,
                  decoration: InputDecoration(labelText: strings.eleveursFieldAdresse),
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _carteFellahController,
                        decoration: InputDecoration(labelText: strings.eleveursFieldCarteFellah),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _nifController,
                        decoration: InputDecoration(labelText: strings.eleveursFieldNif),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _articleController,
                        decoration: InputDecoration(labelText: strings.eleveursFieldArticle),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                const Divider(),
                const SizedBox(height: AppTheme.spaceSm),
                Text(strings.eleveursSectionBank, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppTheme.spaceSm),
                TextFormField(
                  controller: _ribController,
                  decoration: InputDecoration(labelText: strings.eleveursFieldRib),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(20),
                  ],
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return null;
                    return isValidRib(value) ? null : strings.eleveursRibInvalid;
                  },
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppTheme.spaceMd),
                SearchableDropdownField<String>(
                  items: const ['', 'CCP', 'CPA'],
                  itemLabel: (v) => switch (v) {
                    'CCP' => strings.eleveursCompteTypeCcp,
                    'CPA' => strings.eleveursCompteTypeCpa,
                    _ => strings.eleveursCompteTypeNonSpecifie,
                  },
                  value: _compteType ?? '',
                  enabled: _orNull(_ribController.text) != null,
                  decoration: InputDecoration(labelText: strings.eleveursFieldCompteType),
                  onChanged: (v) => setState(() => _compteType = (v == null || v.isEmpty) ? null : v),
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
