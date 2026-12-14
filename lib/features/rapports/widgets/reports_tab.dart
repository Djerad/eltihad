import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../rapports_providers.dart';
import '../rapports_service.dart';
import 'report_table.dart';

/// Report-type selector + period picker, feeding the shared [ReportTable]
/// (CLAUDE.md Phase 6: sales/purchases/milk/stock/expenses/debts reports).
class ReportsTab extends ConsumerStatefulWidget {
  const ReportsTab({super.key});

  @override
  ConsumerState<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends ConsumerState<ReportsTab> {
  ReportType _type = ReportType.ventes;
  late DateTime _start;
  late DateTime _end;

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, 1);
    _end = DateTime(now.year, now.month + 1, 0);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final query = (type: _type, start: _start, end: _end);
    final resultAsync = ref.watch(reportResultProvider(query));
    final isCreances = _type == ReportType.creances;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<ReportType>(
                  initialValue: _type,
                  decoration: InputDecoration(labelText: strings.rapportsFilterType, isDense: true),
                  items: [
                    for (final t in ReportType.values)
                      DropdownMenuItem(value: t, child: Text(strings.rapportsTypeLabel(t.name))),
                  ],
                  onChanged: (value) => setState(() => _type = value!),
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              if (!isCreances)
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(isStart: true),
                    child: InputDecorator(
                      decoration: InputDecoration(labelText: strings.rapportsFilterFrom, isDense: true),
                      child: Text(_dateFormat.format(_start)),
                    ),
                  ),
                ),
              if (!isCreances) const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(isStart: false),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: isCreances ? strings.rapportsFilterToBalance : strings.rapportsFilterTo,
                      isDense: true,
                    ),
                    child: Text(_dateFormat.format(_end)),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: strings.rapportsRefresh,
                onPressed: () => ref.invalidate(reportResultProvider(query)),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                child: resultAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text(strings.errorLabel(error))),
                  data: (result) => ReportTable(
                    title: strings.rapportsTypeLabel(_type.name),
                    periodLabel: isCreances
                        ? strings.rapportsPeriodBalanceAsOf(_dateFormat.format(_end))
                        : strings.rapportsPeriodRange(_dateFormat.format(_start), _dateFormat.format(_end)),
                    result: result,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
