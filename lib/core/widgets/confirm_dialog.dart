import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/locale_providers.dart';

/// Shows a confirmation dialog. Returns true if confirmed. A plain function
/// (not a widget), so it reads the current language via the provider
/// container rather than `ref.watch` — it does not need to rebuild itself.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool danger = false,
}) async {
  final strings = ProviderScope.containerOf(context, listen: false).read(appStringsProvider);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(strings.cancel),
        ),
        FilledButton(
          style: danger
              ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error)
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel ?? strings.confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
