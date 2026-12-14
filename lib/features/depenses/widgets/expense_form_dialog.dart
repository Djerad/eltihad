import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/auth_providers.dart';
import '../depenses_providers.dart';
import '../depenses_service.dart';

/// Create a new expense.
class ExpenseFormDialog extends ConsumerStatefulWidget {
  const ExpenseFormDialog({super.key});

  @override
  ConsumerState<ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends ConsumerState<ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _categoryId;
  DateTime _date = DateTime.now();
  String _paymentMode = expensePaymentModes.first;
  final _montantController = TextEditingController();
  final _libelleController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _montantController.dispose();
    _libelleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      await ref.read(depensesServiceProvider).create(
            actingUser: actingUser,
            categoryId: _categoryId!,
            date: _date,
            montant: (double.parse(_montantController.text.trim().replaceAll(',', '.')) * 100).round(),
            libelle: _libelleController.text,
            paymentMode: _paymentMode,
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
    final categoriesAsync = ref.watch(expenseCategoriesListProvider);
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(strings.depensesExpenseNew),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<int>(
                  initialValue: _categoryId,
                  decoration: InputDecoration(labelText: strings.depensesFieldCategory),
                  items: [for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.nom))],
                  onChanged: (value) => setState(() => _categoryId = value),
                  validator: (v) => v == null ? strings.depensesCategoryRequired : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (error, _) => Text(strings.errorLabel(error)),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: strings.depensesFieldDate),
                        child: Text(DateFormat('dd/MM/yyyy', 'fr_FR').format(_date)),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMd),
                  Expanded(
                    child: TextFormField(
                      controller: _montantController,
                      decoration: InputDecoration(labelText: strings.depensesFieldAmount),
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null)
                          ? strings.depensesAmountInvalid
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMd),
              DropdownButtonFormField<String>(
                initialValue: _paymentMode,
                decoration: InputDecoration(labelText: strings.depensesFieldPaymentMode),
                items: [
                  for (final m in expensePaymentModes)
                    DropdownMenuItem(value: m, child: Text(strings.depensesPaymentModeLabel(m))),
                ],
                onChanged: (value) => setState(() => _paymentMode = value!),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _libelleController,
                decoration: InputDecoration(labelText: strings.depensesFieldLibelle),
              ),
            ],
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
