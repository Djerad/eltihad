import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/next_code.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../clients_providers.dart';
import 'eleveur_link_field.dart';

/// Create/edit a client.
class ClientFormDialog extends ConsumerStatefulWidget {
  const ClientFormDialog({super.key, this.client});

  final Client? client;

  @override
  ConsumerState<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends ConsumerState<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nomController;
  late final TextEditingController _adresseController;
  late final TextEditingController _telephoneController;
  late final TextEditingController _carteFellahController;
  late final TextEditingController _nifController;
  late final TextEditingController _nisController;
  late final TextEditingController _articleController;
  late final TextEditingController _activiteController;
  int? _isEleveurId;
  bool _saving = false;

  bool get _isEditing => widget.client != null;

  @override
  void initState() {
    super.initState();
    final c = widget.client;
    _codeController = TextEditingController(text: c?.code ?? '');
    _nomController = TextEditingController(text: c?.nom ?? '');
    _adresseController = TextEditingController(text: c?.adresse ?? '');
    _telephoneController = TextEditingController(text: c?.telephone ?? '');
    _carteFellahController = TextEditingController(text: c?.carteFellah ?? '');
    _nifController = TextEditingController(text: c?.nif ?? '');
    _nisController = TextEditingController(text: c?.nis ?? '');
    _articleController = TextEditingController(text: c?.article ?? '');
    _activiteController = TextEditingController(text: c?.activite ?? '');
    _isEleveurId = c?.isEleveurId;

    if (!_isEditing) {
      final existingCodes = ref.read(clientsListProvider).valueOrNull?.map((x) => x.code) ?? const [];
      _codeController.text = nextSequentialCode(existingCodes, 'CLI-');
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nomController.dispose();
    _adresseController.dispose();
    _telephoneController.dispose();
    _carteFellahController.dispose();
    _nifController.dispose();
    _nisController.dispose();
    _articleController.dispose();
    _activiteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      final service = ref.read(clientsServiceProvider);
      if (_isEditing) {
        await service.update(
          actingUser: actingUser,
          client: widget.client!.copyWith(
            code: _codeController.text.trim(),
            nom: _nomController.text.trim(),
            adresse: Value(_orNull(_adresseController.text)),
            telephone: Value(_orNull(_telephoneController.text)),
            carteFellah: Value(_orNull(_carteFellahController.text)),
            nif: Value(_orNull(_nifController.text)),
            nis: Value(_orNull(_nisController.text)),
            article: Value(_orNull(_articleController.text)),
            activite: Value(_orNull(_activiteController.text)),
            isEleveurId: Value(_isEleveurId),
          ),
        );
      } else {
        await service.create(
          actingUser: actingUser,
          code: _codeController.text,
          nom: _nomController.text,
          adresse: _adresseController.text,
          telephone: _telephoneController.text,
          carteFellah: _carteFellahController.text,
          nif: _nifController.text,
          nis: _nisController.text,
          article: _articleController.text,
          activite: _activiteController.text,
          isEleveurId: _isEleveurId,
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
      title: Text(_isEditing ? strings.clientsEditTitle : strings.clientsNewLabel),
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
                        decoration: InputDecoration(labelText: strings.clientsFieldCode),
                        validator: (v) => (v == null || v.trim().isEmpty) ? strings.clientsCodeRequired : null,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _telephoneController,
                        decoration: InputDecoration(labelText: strings.clientsFieldTelephone),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                TextFormField(
                  controller: _nomController,
                  decoration: InputDecoration(labelText: strings.clientsFieldNom),
                  validator: (v) => (v == null || v.trim().isEmpty) ? strings.clientsNomRequired : null,
                ),
                const SizedBox(height: AppTheme.spaceMd),
                TextFormField(
                  controller: _adresseController,
                  decoration: InputDecoration(labelText: strings.clientsFieldAdresse),
                ),
                const SizedBox(height: AppTheme.spaceMd),
                TextFormField(
                  controller: _activiteController,
                  decoration: InputDecoration(labelText: strings.clientsFieldActivite),
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _carteFellahController,
                        decoration: InputDecoration(labelText: strings.clientsFieldCarteFellah),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _nifController,
                        decoration: InputDecoration(labelText: strings.clientsFieldNif),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nisController,
                        decoration: InputDecoration(labelText: strings.clientsFieldNis),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _articleController,
                        decoration: InputDecoration(labelText: strings.clientsFieldArticle),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                const Divider(),
                const SizedBox(height: AppTheme.spaceSm),
                EleveurLinkField(
                  currentClientId: widget.client?.id,
                  selectedEleveurId: _isEleveurId,
                  onChanged: (v) => setState(() => _isEleveurId = v),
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
