import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../stock_providers.dart';

/// Records a manual stock correction (inventory count, loss, breakage...).
/// The user simply edits the quantity to its correct value — the dialog
/// computes the +/- delta against the current stock and posts that as the
/// underlying ADJUST movement, so staff never have to do that math
/// themselves.
class StockAdjustmentDialog extends ConsumerStatefulWidget {
  const StockAdjustmentDialog({super.key, required this.produit, required this.currentStock});

  final Produit produit;
  final double currentStock;

  @override
  ConsumerState<StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends ConsumerState<StockAdjustmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantiteController;
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _quantiteController = TextEditingController(text: _trimZero(widget.currentStock));
  }

  @override
  void dispose() {
    _quantiteController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final strings = ref.read(appStringsProvider);
    final newQuantite = double.parse(_quantiteController.text.trim().replaceAll(',', '.'));
    final delta = newQuantite - widget.currentStock;
    if (delta == 0) {
      showErrorSnackbar(context, strings.stockQuantiteUnchanged);
      return;
    }

    setState(() => _saving = true);
    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      await ref.read(stockServiceProvider).createAdjustment(
            actingUser: actingUser,
            produitId: widget.produit.id,
            quantite: delta,
            note: _noteController.text,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      final message = e is StateError ? e.message : strings.genericError;
      if (mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static String _trimZero(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toString();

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
              Text(
                strings.stockCurrentStockLabel(_trimZero(widget.currentStock)),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _quantiteController,
                decoration: InputDecoration(labelText: strings.stockFieldQuantite),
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
