import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../../eleveurs/eleveurs_providers.dart';
import '../lait_providers.dart';

/// Generates a new DRAFT statement for a breeder over a period, or edits
/// the `primes` of an existing DRAFT one (totals are always recomputed
/// server-side — see [LaitService]).
class MilkStatementFormDialog extends ConsumerStatefulWidget {
  const MilkStatementFormDialog({super.key, this.statement});

  final MilkStatement? statement;

  @override
  ConsumerState<MilkStatementFormDialog> createState() => _MilkStatementFormDialogState();
}

class _MilkStatementFormDialogState extends ConsumerState<MilkStatementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _eleveurId;
  late DateTime _periodStart;
  late DateTime _periodEnd;
  late final TextEditingController _primesController;
  bool _saving = false;

  bool get _isEditing => widget.statement != null;

  @override
  void initState() {
    super.initState();
    final s = widget.statement;
    _eleveurId = s?.eleveurId;
    final now = DateTime.now();
    _periodStart = s?.periodStart ?? DateTime(now.year, now.month, 1);
    _periodEnd = s?.periodEnd ?? DateTime(now.year, now.month + 1, 0);
    _primesController = TextEditingController(text: s == null ? '0' : s.primes.toString());
  }

  @override
  void dispose() {
    _primesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _periodStart : _periodEnd,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => isStart ? _periodStart = picked : _periodEnd = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final primes = double.parse(_primesController.text.trim().replaceAll(',', '.')).round();

    try {
      final service = ref.read(laitServiceProvider);
      if (_isEditing) {
        await service.updateDraftStatement(statementId: widget.statement!.id, primes: primes);
      } else {
        await service.generateStatement(
          eleveurId: _eleveurId!,
          periodStart: _periodStart,
          periodEnd: _periodEnd,
          primes: primes,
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

  @override
  Widget build(BuildContext context) {
    final eleveursAsync = ref.watch(eleveursListProvider);
    final strings = ref.watch(appStringsProvider);
    final dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');

    return AlertDialog(
      title: Text(_isEditing ? strings.laitStatementDialogEdit : strings.laitStatementDialogNew),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isEditing)
                Text(strings.laitStatementEditLocked, style: Theme.of(context).textTheme.bodySmall)
              else
                eleveursAsync.when(
                  data: (eleveurs) {
                    final active = eleveurs.where((e) => e.active).toList();
                    return SearchableDropdownField<Eleveur>(
                      items: active,
                      itemLabel: (e) => '${e.code} — ${e.nom} ${e.prenom ?? ''}',
                      value: active.where((e) => e.id == _eleveurId).firstOrNull,
                      decoration: InputDecoration(labelText: strings.laitColEleveur),
                      matcher: (e, q) =>
                          e.nom.toLowerCase().contains(q) ||
                          e.code.toLowerCase().contains(q) ||
                          (e.prenom ?? '').toLowerCase().contains(q),
                      onChanged: (e) => setState(() => _eleveurId = e?.id),
                      validator: (v) => v == null ? strings.laitFieldEleveurRequired : null,
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Text(strings.errorLabel(error)),
                ),
              const SizedBox(height: AppTheme.spaceMd),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _isEditing ? null : () => _pickDate(isStart: true),
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: strings.laitFieldPeriodeDu),
                        child: Text(dateFormat.format(_periodStart)),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMd),
                  Expanded(
                    child: InkWell(
                      onTap: _isEditing ? null : () => _pickDate(isStart: false),
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: strings.laitFieldPeriodeAu),
                        child: Text(dateFormat.format(_periodEnd)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _primesController,
                decoration: InputDecoration(labelText: strings.laitFieldPrimesDa),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null)
                    ? strings.laitInvalidValue
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_isEditing ? strings.save : strings.laitGenerate),
        ),
      ],
    );
  }
}
