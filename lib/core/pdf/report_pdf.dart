import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'pdf_fonts.dart';

/// Builds a generic tabular report PDF (CLAUDE.md Phase 6: "export PDF
/// and Excel" for the sales/purchases/milk/stock/expenses/debts
/// reports). Landscape A4 — report tables tend to be wide.
Future<Uint8List> buildReportPdf({
  required String title,
  required String periodLabel,
  required List<String> headers,
  required List<List<String>> rows,
  List<String>? totalsRow,
}) async {
  final pdf = pw.Document(theme: await loadAppPdfTheme());

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(24),
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Text(periodLabel, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 8),
          pw.Divider(thickness: 1),
        ],
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text('Page ${context.pageNumber}/${context.pagesCount}', style: const pw.TextStyle(fontSize: 7)),
      ),
      build: (context) => [
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          cellStyle: const pw.TextStyle(fontSize: 8),
          headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFE8F0E8)),
          headers: headers,
          data: rows,
        ),
        if (totalsRow != null) ...[
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headerCount: 0,
            cellStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
            border: null,
            data: [totalsRow],
          ),
        ],
      ],
    ),
  );

  return pdf.save();
}

Future<void> printReport({
  required String title,
  required String periodLabel,
  required List<String> headers,
  required List<List<String>> rows,
  List<String>? totalsRow,
}) async {
  final bytes = await buildReportPdf(
    title: title,
    periodLabel: periodLabel,
    headers: headers,
    rows: rows,
    totalsRow: totalsRow,
  );
  await Printing.layoutPdf(onLayout: (format) async => bytes, name: title, format: PdfPageFormat.a4.landscape);
}
