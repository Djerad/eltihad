import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../settings_providers.dart';

/// Create/edit a tax bracket. Amounts are whole dinars (CLAUDE.md rule 7);
/// the rate is entered as a percentage (e.g. 19 -> 0.19).
class TaxBracketFormDialog extends ConsumerStatefulWidget {
  const TaxBracketFormDialog({super.key, this.bracket});

  final TaxBracket? bracket;

  @override
  ConsumerState<TaxBracketFormDialog> createState() => _TaxBracketFormDialogState();
}

class _TaxBracketFormDialogState extends ConsumerState<TaxBracketFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  late final TextEditingController _rateController;
  bool _saving = false;

  bool get _isEditing => widget.bracket != null;

  @override
  void initState() {
    super.initState();
    final b = widget.bracket;
    _type = b?.type ?? 'TIMBRE';
    _minController = TextEditingController(text: b == null ? '0' : b.minAmount.toString());
    _maxController = TextEditingController(text: b?.maxAmount == null ? '' : b!.maxAmount!.toString());
    _rateController = TextEditingController(text: b == null ? '' : (b.rate * 100).toString());
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final minAmount = double.parse(_minController.text.replaceAll(',', '.')).round();
    final maxText = _maxController.text.trim();
    final maxAmount = maxText.isEmpty ? null : double.parse(maxText.replaceAll(',', '.')).round();
    final rate = double.parse(_rateController.text.replaceAll(',', '.')) / 100;

    try {
      final service = ref.read(settingsServiceProvider);
      if (_isEditing) {
        await service.updateTaxBracket(
          widget.bracket!.copyWith(type: _type, minAmount: minAmount, maxAmount: Value(maxAmount), rate: rate),
        );
      } else {
        await service.createTaxBracket(type: _type, minAmount: minAmount, maxAmount: maxAmount, rate: rate);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) showErrorSnackbar(context, ref.read(appStringsProvider).errorSaving);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(_isEditing ? strings.settingsRateDialogEdit : strings.settingsRateDialogNew),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SearchableDropdownField<String>(
                items: const ['TVA', 'TIMBRE'],
                itemLabel: (v) => v == 'TVA' ? strings.settingsTypeTva : strings.settingsTypeTimbre,
                value: _type,
                decoration: InputDecoration(labelText: strings.settingsColType),
                onChanged: (value) => setState(() => _type = value ?? _type),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _rateController,
                decoration: InputDecoration(labelText: strings.settingsFieldRatePercent, suffixText: '%'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || double.tryParse(v.replaceAll(',', '.')) == null)
                    ? strings.settingsInvalidRate
                    : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _minController,
                decoration: InputDecoration(labelText: strings.settingsFieldMinAmount),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || double.tryParse(v.replaceAll(',', '.')) == null)
                    ? strings.settingsInvalidAmount
                    : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _maxController,
                decoration: InputDecoration(
                  labelText: strings.settingsFieldMaxAmount,
                  helperText: strings.settingsMaxAmountHelper,
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty || double.tryParse(v.replaceAll(',', '.')) != null)
                    ? null
                    : strings.settingsInvalidAmount,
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
