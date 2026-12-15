import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../../depenses/depenses_service.dart' show expensePaymentModes;
import '../fournisseurs_providers.dart';

/// Records a payment made to a supplier, reducing the amount owed them.
/// Mirrors `ClientPaymentDialog`.
class FournisseurPaymentDialog extends ConsumerStatefulWidget {
  const FournisseurPaymentDialog({super.key, required this.fournisseur, required this.balance});

  final Fournisseur fournisseur;
  final int balance;

  @override
  ConsumerState<FournisseurPaymentDialog> createState() => _FournisseurPaymentDialogState();
}

class _FournisseurPaymentDialogState extends ConsumerState<FournisseurPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _montantController;
  final _libelleController = TextEditingController();
  String _paymentMode = expensePaymentModes.first;
  bool _saving = false;

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    final suggested = widget.balance > 0 ? widget.balance : 0;
    _montantController = TextEditingController(text: suggested == 0 ? '' : suggested.toString());
  }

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
      await ref.read(fournisseursServiceProvider).recordPayment(
            actingUser: actingUser,
            fournisseurId: widget.fournisseur.id,
            montant: double.parse(_montantController.text.trim().replaceAll(',', '.')).round(),
            paymentMode: _paymentMode,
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
      title: Text(strings.fournisseursPaymentTitle(widget.fournisseur.nom)),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${strings.fournisseursCurrentBalanceLabel} ${_amountFormat.format(widget.balance)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _montantController,
                decoration: InputDecoration(labelText: strings.fournisseursFieldMontantPaye),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final parsed = v == null ? null : double.tryParse(v.trim().replaceAll(',', '.'));
                  if (parsed == null || parsed <= 0) return strings.fournisseursInvalidMontant;
                  if (parsed > widget.balance) return strings.fournisseursMontantExceedsBalance;
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMd),
              SearchableDropdownField<String>(
                items: expensePaymentModes,
                itemLabel: (m) => m,
                value: _paymentMode,
                decoration: InputDecoration(labelText: strings.fournisseursFieldPaymentMode),
                onChanged: (value) => setState(() => _paymentMode = value ?? _paymentMode),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _libelleController,
                decoration: InputDecoration(labelText: strings.fournisseursFieldLibelle),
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
