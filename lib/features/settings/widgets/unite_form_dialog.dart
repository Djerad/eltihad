import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/auth_providers.dart';
import '../settings_providers.dart';

/// Create a new product unit (ADMIN only, like the rest of Paramètres).
class UniteFormDialog extends ConsumerStatefulWidget {
  const UniteFormDialog({super.key});

  @override
  ConsumerState<UniteFormDialog> createState() => _UniteFormDialogState();
}

class _UniteFormDialogState extends ConsumerState<UniteFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      await ref.read(settingsServiceProvider).createUnite(actingUser: actingUser, nom: _nomController.text);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      final message = e is StateError ? e.message : ref.read(appStringsProvider).genericError;
      if (mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(strings.settingsUniteNew),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _nomController,
            decoration: InputDecoration(labelText: strings.settingsFieldUniteNom),
            validator: (v) => (v == null || v.trim().isEmpty) ? strings.settingsUniteNomRequired : null,
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(onPressed: _saving ? null : _submit, child: Text(strings.add)),
      ],
    );
  }
}
