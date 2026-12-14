import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/excel/report_excel.dart';
import '../../../core/pdf/report_pdf.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../rapports_service.dart';

/// Renders one [ReportResult] as a dense table with Export PDF / Export
/// Excel actions (CLAUDE.md Phase 6). The same widget serves every report
/// type since they all share this {headers, rows, totalsRow} shape.
class ReportTable extends ConsumerWidget {
  const ReportTable({super.key, required this.title, required this.periodLabel, required this.result});

  final String title;
  final String periodLabel;
  final ReportResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(periodLabel, style: Theme.of(context).textTheme.bodySmall),
            ),
            TextButton.icon(
              onPressed: () => _exportPdf(context, strings),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: Text(strings.rapportsExportPdf),
            ),
            const SizedBox(width: AppTheme.spaceSm),
            TextButton.icon(
              onPressed: () => _exportExcel(context, strings),
              icon: const Icon(Icons.table_chart_outlined, size: 18),
              label: Text(strings.rapportsExportExcel),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Expanded(
          child: result.rows.isEmpty
              ? Center(child: Text(strings.rapportsNoDataForPeriod))
              : SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                      child: DataTable(
                        columns: [for (final h in result.headers) DataColumn(label: Text(h))],
                        rows: [
                          for (final row in result.rows)
                            DataRow(cells: [for (final cell in row) DataCell(Text(cell))]),
                          if (result.totalsRow != null)
                            DataRow(
                              color: WidgetStateProperty.all(AppTheme.backgroundColor),
                              cells: [
                                for (final cell in result.totalsRow!)
                                  DataCell(Text(cell, style: const TextStyle(fontWeight: FontWeight.bold))),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _exportPdf(BuildContext context, AppStrings strings) async {
    try {
      await printReport(
        title: title,
        periodLabel: periodLabel,
        headers: result.headers,
        rows: result.rows,
        totalsRow: result.totalsRow,
      );
    } catch (_) {
      if (context.mounted) showErrorSnackbar(context, strings.rapportsExportPdfError);
    }
  }

  Future<void> _exportExcel(BuildContext context, AppStrings strings) async {
    try {
      final bytes = buildReportExcel(
        title: title,
        headers: result.headers,
        rows: result.rows,
        totalsRow: result.totalsRow,
      );
      final path = await saveReportExcel(fileNamePrefix: title, bytes: bytes);
      if (!context.mounted) return;
      if (path != null) showSuccessSnackbar(context, strings.rapportsExcelCreated(path));
    } catch (_) {
      if (context.mounted) showErrorSnackbar(context, strings.rapportsExportExcelError);
    }
  }
}
