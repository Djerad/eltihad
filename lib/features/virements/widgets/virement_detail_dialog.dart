import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../bank_transfer_providers.dart';

final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

/// Read-only snapshot of one export's beneficiary lines — the RIB and
/// amount exactly as they were at export time (CLAUDE.md section 7's
/// "RIB and amount snapshot at export time").
class VirementDetailDialog extends ConsumerWidget {
  const VirementDetailDialog({super.key, required this.exportId});

  final int exportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final detailAsync = ref.watch(bankTransferExportDetailProvider(exportId));

    return AlertDialog(
      title: Text(strings.virementsDetailTitle),
      content: SizedBox(
        width: 560,
        height: 420,
        child: detailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text(strings.errorLabel(error))),
          data: (detail) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(detail.export.reference, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppTheme.spaceSm),
              Expanded(
                child: ListView.separated(
                  itemCount: detail.lines.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final line = detail.lines[index];
                    return ListTile(
                      dense: true,
                      title: Text(line.beneficiaireNom),
                      subtitle: Text('RIB : ${line.rib}'),
                      trailing: Text(
                        _amountFormat.format(line.montant / 100),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
      ],
    );
  }
}
