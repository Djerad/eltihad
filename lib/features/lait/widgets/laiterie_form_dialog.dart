import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../laiteries_providers.dart';

/// Create/edit a dairy.
class LaiterieFormDialog extends ConsumerStatefulWidget {
  const LaiterieFormDialog({super.key, this.laiterie});

  final Laiterie? laiterie;

  @override
  ConsumerState<LaiterieFormDialog> createState() => _LaiterieFormDialogState();
}

class _LaiterieFormDialogState extends ConsumerState<LaiterieFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late final TextEditingController _adresseController;
  late final TextEditingController _telephoneController;
  bool _saving = false;

  bool get _isEditing => widget.laiterie != null;

  @override
  void initState() {
    super.initState();
    final l = widget.laiterie;
    _nomController = TextEditingController(text: l?.nom ?? '');
    _adresseController = TextEditingController(text: l?.adresse ?? '');
    _telephoneController = TextEditingController(text: l?.telephone ?? '');
  }

  @override
  void dispose() {
    _nomController.dispose();
    _adresseController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      final service = ref.read(laiteriesServiceProvider);
      if (_isEditing) {
        await service.update(
          actingUser: actingUser,
          laiterie: widget.laiterie!.copyWith(
            nom: _nomController.text.trim(),
            adresse: Value(_orNull(_adresseController.text)),
            telephone: Value(_orNull(_telephoneController.text)),
          ),
        );
      } else {
        await service.create(
          actingUser: actingUser,
          nom: _nomController.text,
          adresse: _adresseController.text,
          telephone: _telephoneController.text,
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
      title: Text(_isEditing ? strings.laitLaiterieDialogEdit : strings.laitLaiterieDialogNew),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nomController,
                decoration: InputDecoration(labelText: strings.laitColNom),
                validator: (v) => (v == null || v.trim().isEmpty) ? strings.laitFieldNomRequired : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _adresseController,
                decoration: InputDecoration(labelText: strings.laitColAdresse),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _telephoneController,
                decoration: InputDecoration(labelText: strings.laitColTelephone),
              ),
            ],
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
