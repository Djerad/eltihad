import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../laiteries_providers.dart';
import '../lait_providers.dart';

final _qtyFormat = NumberFormat.decimalPattern('fr_FR');

/// Create/edit a milk delivery to a dairy.
class MilkDeliveryFormDialog extends ConsumerStatefulWidget {
  const MilkDeliveryFormDialog({super.key, this.delivery});

  final MilkDelivery? delivery;

  @override
  ConsumerState<MilkDeliveryFormDialog> createState() => _MilkDeliveryFormDialogState();
}

class _MilkDeliveryFormDialogState extends ConsumerState<MilkDeliveryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _laiterieId;
  late DateTime _date;
  late final TextEditingController _litresController;
  late final TextEditingController _prixController;
  late final TextEditingController _noteController;
  bool _saving = false;

  bool get _isEditing => widget.delivery != null;

  @override
  void initState() {
    super.initState();
    final d = widget.delivery;
    _laiterieId = d?.laiterieId;
    _date = d?.date ?? DateTime.now();
    _litresController = TextEditingController(text: d == null ? '' : d.litres.toString());
    _prixController = TextEditingController(text: d == null ? '' : d.prixUnitaire.toString());
    _noteController = TextEditingController(text: d?.note ?? '');
  }

  @override
  void dispose() {
    _litresController.dispose();
    _prixController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final litres = double.parse(_litresController.text.trim().replaceAll(',', '.'));
    final prixUnitaire = double.parse(_prixController.text.trim().replaceAll(',', '.')).round();

    try {
      final service = ref.read(laitServiceProvider);
      if (_isEditing) {
        await service.updateDelivery(widget.delivery!.copyWith(
          laiterieId: _laiterieId!,
          date: _date,
          litres: litres,
          prixUnitaire: prixUnitaire,
          note: Value(_orNull(_noteController.text)),
        ));
      } else {
        await service.createDelivery(
          laiterieId: _laiterieId!,
          date: _date,
          litres: litres,
          prixUnitaire: prixUnitaire,
          note: _noteController.text,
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

  Widget _availableMilkBadge(AppStrings strings) {
    final availableAsync = ref.watch(
      availableMilkProvider((date: _date, excludingDeliveryId: widget.delivery?.id)),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${strings.laitAvailableMilk} : ',
              style: TextStyle(color: AppTheme.primaryGreen.withValues(alpha: 0.85), fontSize: 12),
            ),
            TextSpan(
              text: availableAsync.when(
                data: (value) => '${_qtyFormat.format(value)} L',
                loading: () => '…',
                error: (_, _) => '-',
              ),
              style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _laiterieDropdown() {
    final laiteriesAsync = ref.watch(laiteriesListProvider);
    final strings = ref.watch(appStringsProvider);
    return laiteriesAsync.when(
      data: (laiteries) => SearchableDropdownField<Laiterie>(
        items: laiteries,
        itemLabel: (l) => l.nom,
        value: laiteries.where((l) => l.id == _laiterieId).firstOrNull,
        decoration: InputDecoration(labelText: strings.laitColLaiterie),
        onChanged: (l) => setState(() => _laiterieId = l?.id),
        validator: (v) => v == null ? strings.laitFieldLaiterieRequired : null,
      ),
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Text(strings.errorLabel(error)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(_isEditing ? strings.laitDeliveryDialogEdit : strings.laitDeliveryDialogNew),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _laiterieDropdown(),
              const SizedBox(height: AppTheme.spaceMd),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: strings.laitColDate),
                        child: Text(DateFormat('dd/MM/yyyy', 'fr_FR').format(_date)),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMd),
                  Expanded(
                    child: TextFormField(
                      controller: _litresController,
                      decoration: InputDecoration(labelText: strings.laitColLitres),
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null)
                          ? strings.laitInvalidValue
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceSm),
              _availableMilkBadge(strings),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _prixController,
                decoration: InputDecoration(labelText: strings.laitFieldPrixUnitaireDa),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null)
                    ? strings.laitInvalidValue
                    : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(labelText: strings.laitColNote),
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
