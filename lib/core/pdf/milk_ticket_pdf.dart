import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../database/app_database.dart';
import '../../database/settings_keys.dart';
import 'pdf_fonts.dart';

final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);
final _qtyFormat = NumberFormat.decimalPattern('fr_FR');
final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

/// Builds the 80mm payment ticket for a validated/paid milk statement
/// (CLAUDE.md Phase 4).
Future<Uint8List> buildMilkTicketPdf({
  required MilkStatement statement,
  required String eleveurNom,
  required Map<String, String> coopSettings,
}) async {
  final pdf = pw.Document(theme: await loadAppPdfTheme());

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(
            child: pw.Text(
              coopSettings[SettingsKeys.nom] ?? '',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
              textAlign: pw.TextAlign.center,
            ),
          ),
          if ((coopSettings[SettingsKeys.adresse] ?? '').isNotEmpty)
            pw.Center(
              child: pw.Text(coopSettings[SettingsKeys.adresse]!, style: const pw.TextStyle(fontSize: 8)),
            ),
          pw.SizedBox(height: 6),
          pw.Divider(thickness: 0.7),
          pw.Center(
            child: pw.Text('RELEVÉ DE PAIEMENT LAIT', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 6),
          _row('Éleveur', eleveurNom),
          _row('Période', '${_dateFormat.format(statement.periodStart)} - ${_dateFormat.format(statement.periodEnd)}'),
          pw.Divider(thickness: 0.5),
          _row('Total litres', _qtyFormat.format(statement.totalLitres)),
          _row('Montant lait', _amountFormat.format(statement.montantLait / 100)),
          _row('Primes', _amountFormat.format(statement.primes / 100)),
          _row('Déduction aliments', _amountFormat.format(statement.deductionAliments / 100)),
          pw.Divider(thickness: 0.5),
          _row('NET À PAYER', _amountFormat.format(statement.net / 100), bold: true),
          pw.SizedBox(height: 10),
          pw.Text('Imprimé le ${_dateTimeFormat.format(DateTime.now())}', style: const pw.TextStyle(fontSize: 7)),
          pw.SizedBox(height: 16),
          pw.Text('Signature éleveur :', style: const pw.TextStyle(fontSize: 8)),
          pw.SizedBox(height: 20),
          pw.Divider(thickness: 0.5),
        ],
      ),
    ),
  );

  return pdf.save();
}

Future<void> printMilkTicket({
  required MilkStatement statement,
  required String eleveurNom,
  required Map<String, String> coopSettings,
}) async {
  final bytes = await buildMilkTicketPdf(statement: statement, eleveurNom: eleveurNom, coopSettings: coopSettings);
  await Printing.layoutPdf(
    onLayout: (format) async => bytes,
    name: 'Releve_lait_${statement.eleveurId}_${statement.id}',
    format: PdfPageFormat.roll80,
  );
}

pw.Widget _row(String label, String value, {bool bold = false}) {
  final style = pw.TextStyle(fontSize: bold ? 10 : 9, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 1),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value, style: style),
      ],
    ),
  );
}
