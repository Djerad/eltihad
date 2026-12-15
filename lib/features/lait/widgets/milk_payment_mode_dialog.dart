import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../achats/achats_service.dart' show achatPaymentModes;

/// Asks which payment mode was used before recording a milk statement
/// payment, then returns it (or null if cancelled). Only `Espèces` posts a
/// cash-register movement in `LaitService.recordPayment` — Chèque,
/// Virement and Crédit don't move money out of the physical till.
Future<String?> showMilkPaymentModeDialog(BuildContext context, {required String message}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _MilkPaymentModeDialog(message: message),
  );
}

class _MilkPaymentModeDialog extends ConsumerStatefulWidget {
  const _MilkPaymentModeDialog({required this.message});

  final String message;

  @override
  ConsumerState<_MilkPaymentModeDialog> createState() => _MilkPaymentModeDialogState();
}

class _MilkPaymentModeDialogState extends ConsumerState<_MilkPaymentModeDialog> {
  String _paymentMode = achatPaymentModes.first;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(strings.laitRecordPaymentTitle),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message),
            const SizedBox(height: AppTheme.spaceMd),
            SearchableDropdownField<String>(
              items: achatPaymentModes,
              itemLabel: strings.laitPaymentModeLabel,
              value: _paymentMode,
              decoration: InputDecoration(labelText: strings.laitFieldPaymentMode),
              onChanged: (value) => setState(() => _paymentMode = value ?? _paymentMode),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_paymentMode),
          child: Text(strings.confirm),
        ),
      ],
    );
  }
}
