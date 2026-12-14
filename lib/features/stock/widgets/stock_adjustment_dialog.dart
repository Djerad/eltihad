import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../stock_providers.dart';

/// Records a manual stock correction (inventory count, loss, breakage...).
/// Positive quantity increases stock, negative decreases it.
class StockAdjustmentDialog extends ConsumerStatefulWidget {
  const StockAdjustmentDialog({super.key, required this.produit});

  final Produit produit;

  @override
  ConsumerState<StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends ConsumerState<StockAdjustmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantiteController = TextEditingController();
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _quantiteController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      await ref.read(stockServiceProvider).createAdjustment(
            actingUser: actingUser,
            produitId: widget.produit.id,
            quantite: double.parse(_quantiteController.text.trim().replaceAll(',', '.')),
            note: _noteController.text,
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
      title: Text(strings.stockAdjustTitle(widget.produit.designation)),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _quantiteController,
                decoration: InputDecoration(
                  labelText: strings.stockFieldQuantite,
                  helperText: strings.stockQuantiteHelper,
                ),
                keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                validator: (v) =>
                    (v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null)
                        ? strings.stockInvalidQuantite
                        : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(labelText: strings.stockFieldMotif),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(onPressed: _saving ? null : _submit, child: Text(strings.stockValidate)),
      ],
    );
  }
}
