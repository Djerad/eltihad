import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../fournisseurs_providers.dart';

/// Create/edit a supplier.
class FournisseurFormDialog extends ConsumerStatefulWidget {
  const FournisseurFormDialog({super.key, this.fournisseur});

  final Fournisseur? fournisseur;

  @override
  ConsumerState<FournisseurFormDialog> createState() => _FournisseurFormDialogState();
}

class _FournisseurFormDialogState extends ConsumerState<FournisseurFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late final TextEditingController _adresseController;
  late final TextEditingController _telephoneController;
  late final TextEditingController _nifController;
  late final TextEditingController _nisController;
  late final TextEditingController _articleController;
  late final TextEditingController _rcController;
  bool _saving = false;

  bool get _isEditing => widget.fournisseur != null;

  @override
  void initState() {
    super.initState();
    final f = widget.fournisseur;
    _nomController = TextEditingController(text: f?.nom ?? '');
    _adresseController = TextEditingController(text: f?.adresse ?? '');
    _telephoneController = TextEditingController(text: f?.telephone ?? '');
    _nifController = TextEditingController(text: f?.nif ?? '');
    _nisController = TextEditingController(text: f?.nis ?? '');
    _articleController = TextEditingController(text: f?.article ?? '');
    _rcController = TextEditingController(text: f?.rc ?? '');
  }

  @override
  void dispose() {
    _nomController.dispose();
    _adresseController.dispose();
    _telephoneController.dispose();
    _nifController.dispose();
    _nisController.dispose();
    _articleController.dispose();
    _rcController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      final service = ref.read(fournisseursServiceProvider);
      if (_isEditing) {
        await service.update(
          actingUser: actingUser,
          fournisseur: widget.fournisseur!.copyWith(
            nom: _nomController.text.trim(),
            adresse: Value(_orNull(_adresseController.text)),
            telephone: Value(_orNull(_telephoneController.text)),
            nif: Value(_orNull(_nifController.text)),
            nis: Value(_orNull(_nisController.text)),
            article: Value(_orNull(_articleController.text)),
            rc: Value(_orNull(_rcController.text)),
          ),
        );
      } else {
        await service.create(
          actingUser: actingUser,
          nom: _nomController.text,
          adresse: _adresseController.text,
          telephone: _telephoneController.text,
          nif: _nifController.text,
          nis: _nisController.text,
          article: _articleController.text,
          rc: _rcController.text,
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
      title: Text(_isEditing ? strings.fournisseursEditTitle : strings.fournisseursNewLabel),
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
                        controller: _nomController,
                        decoration: InputDecoration(labelText: strings.fournisseursFieldNom),
                        validator: (v) => (v == null || v.trim().isEmpty) ? strings.fournisseursNomRequired : null,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _telephoneController,
                        decoration: InputDecoration(labelText: strings.fournisseursFieldTelephone),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                TextFormField(
                  controller: _adresseController,
                  decoration: InputDecoration(labelText: strings.fournisseursFieldAdresse),
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nifController,
                        decoration: InputDecoration(labelText: strings.fournisseursFieldNif),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _nisController,
                        decoration: InputDecoration(labelText: strings.fournisseursFieldNis),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _articleController,
                        decoration: InputDecoration(labelText: strings.fournisseursFieldArticle),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _rcController,
                        decoration: InputDecoration(labelText: strings.fournisseursFieldRc),
                      ),
                    ),
                  ],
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
