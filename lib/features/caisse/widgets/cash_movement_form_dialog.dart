import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/auth_providers.dart';
import '../caisse_providers.dart';

/// Records a manual cash movement (owner capital, bank deposit/withdrawal...).
class CashMovementFormDialog extends ConsumerStatefulWidget {
  const CashMovementFormDialog({super.key});

  @override
  ConsumerState<CashMovementFormDialog> createState() => _CashMovementFormDialogState();
}

class _CashMovementFormDialogState extends ConsumerState<CashMovementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'IN';
  final _montantController = TextEditingController();
  final _libelleController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _montantController.dispose();
    _libelleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      await ref.read(caisseServiceProvider).createManualMovement(
            actingUser: actingUser,
            type: _type,
            montant: (double.parse(_montantController.text.trim().replaceAll(',', '.')) * 100).round(),
            libelle: _libelleController.text,
          );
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
      title: Text(strings.caisseDialogTitle),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'IN', label: Text(strings.caisseTypeIn), icon: const Icon(Icons.arrow_downward)),
                  ButtonSegment(value: 'OUT', label: Text(strings.caisseTypeOut), icon: const Icon(Icons.arrow_upward)),
                ],
                selected: {_type},
                onSelectionChanged: (selection) => setState(() => _type = selection.first),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _montantController,
                decoration: InputDecoration(labelText: strings.caisseFieldAmount),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null)
                    ? strings.caisseAmountInvalid
                    : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _libelleController,
                decoration: InputDecoration(labelText: strings.caisseFieldLabel),
                validator: (v) => (v == null || v.trim().isEmpty) ? strings.caisseLabelRequired : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(onPressed: _saving ? null : _submit, child: Text(strings.save)),
      ],
    );
  }
}
