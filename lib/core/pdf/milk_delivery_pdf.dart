import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../database/app_database.dart';
import '../../database/settings_keys.dart';
import 'pdf_fonts.dart';

final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);
final _qtyFormat = NumberFormat.decimalPattern('fr_FR');
final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

/// Builds the A4 "facture" the cooperative hands to the dairy for one
/// milk delivery (CLAUDE.md Phase 4) — same document shape as
/// `achat_pdf.dart`'s Bon d'entrée, but there is no `documents` row behind
/// a [MilkDelivery] (no numbering, no TVA/timbre: this isn't a commercial
/// sale under CLAUDE.md rule 5), so the delivery's own `id` stands in as
/// the reference.
Future<Uint8List> buildMilkDeliveryPdf({
  required MilkDelivery delivery,
  required Laiterie laiterie,
  required Map<String, String> coopSettings,
}) async {
  final pdf = pw.Document(theme: await loadAppPdfTheme());
  final logo = await loadAppLogo();
  final total = (delivery.litres * delivery.prixUnitaire).round();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      header: (context) => _header(delivery, coopSettings, logo),
      footer: (context) => _footer(context),
      build: (context) => [
        pw.SizedBox(height: 12),
        _laiterieBox(laiterie),
        pw.SizedBox(height: 12),
        _linesTable(delivery, total),
        pw.SizedBox(height: 28),
        _signatureBoxes(),
      ],
    ),
  );

  return pdf.save();
}

Future<void> printMilkDeliveryDocument({
  required MilkDelivery delivery,
  required Laiterie laiterie,
  required Map<String, String> coopSettings,
}) async {
  final bytes = await buildMilkDeliveryPdf(delivery: delivery, laiterie: laiterie, coopSettings: coopSettings);
  await Printing.layoutPdf(
    onLayout: (format) async => bytes,
    name: 'Facture_livraison_lait_${delivery.id}',
  );
}

pw.Widget _header(MilkDelivery delivery, Map<String, String> settings, pw.MemoryImage logo) {
  final nom = settings[SettingsKeys.nom] ?? '';
  final adresse = settings[SettingsKeys.adresse] ?? '';
  final telephone = settings[SettingsKeys.telephone] ?? '';
  final nif = settings[SettingsKeys.nif] ?? '';
  final nis = settings[SettingsKeys.nis] ?? '';
  final article = settings[SettingsKeys.article] ?? '';

  return pw.Column(
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 55,
            height: 55,
            margin: const pw.EdgeInsets.only(right: 10),
            child: pw.Image(logo, fit: pw.BoxFit.contain),
          ),
          pw.Expanded(
            flex: 2,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(nom, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                if (adresse.isNotEmpty) pw.Text(adresse, style: const pw.TextStyle(fontSize: 9)),
                if (telephone.isNotEmpty) pw.Text('Tél : $telephone', style: const pw.TextStyle(fontSize: 9)),
                pw.SizedBox(height: 4),
                if (nif.isNotEmpty) pw.Text('NIF : $nif', style: const pw.TextStyle(fontSize: 8)),
                if (nis.isNotEmpty) pw.Text('NIS : $nis', style: const pw.TextStyle(fontSize: 8)),
                if (article.isNotEmpty) pw.Text('N° Article : $article', style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('FACTURE LIVRAISON LAIT', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.Text('Réf. n° ${delivery.id}', style: const pw.TextStyle(fontSize: 11)),
                pw.Text('Date : ${_dateFormat.format(delivery.date)}', style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 10),
      pw.Divider(thickness: 1.2),
    ],
  );
}

pw.Widget _laiterieBox(Laiterie laiterie) {
  return pw.Container(
    padding: const pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Laiterie', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
        pw.Text(laiterie.nom, style: const pw.TextStyle(fontSize: 11)),
        if ((laiterie.adresse ?? '').isNotEmpty) pw.Text(laiterie.adresse!, style: const pw.TextStyle(fontSize: 9)),
        if ((laiterie.telephone ?? '').isNotEmpty)
          pw.Text('Tél : ${laiterie.telephone}', style: const pw.TextStyle(fontSize: 9)),
      ],
    ),
  );
}

pw.Widget _linesTable(MilkDelivery delivery, int total) {
  return pw.Column(
    children: [
      pw.TableHelper.fromTextArray(
        headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
        cellStyle: const pw.TextStyle(fontSize: 9),
        headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFE8F0E8)),
        cellAlignments: const {0: pw.Alignment.centerLeft, 1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight},
        headers: const ['Désignation', 'Litres', 'Prix unitaire', 'Total'],
        data: [
          [
            'Lait cru livré${(delivery.note ?? '').isNotEmpty ? ' — ${delivery.note}' : ''}',
            '${_qtyFormat.format(delivery.litres)} L',
            _amountFormat.format(delivery.prixUnitaire),
            _amountFormat.format(total),
          ],
        ],
      ),
      pw.SizedBox(height: 8),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Total : ${_amountFormat.format(total)}',
          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
        ),
      ),
    ],
  );
}

pw.Widget _signatureBoxes() {
  pw.Widget box(String label) => pw.Expanded(
        child: pw.Container(
          height: 70,
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
          child: pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
        ),
      );

  return pw.Row(
    children: [box('Livré par'), pw.SizedBox(width: 16), box('Reçu — Cachet et signature')],
  );
}

pw.Widget _footer(pw.Context context) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text('Imprimé le ${_dateTimeFormat.format(DateTime.now())}', style: const pw.TextStyle(fontSize: 7)),
      pw.Text('Page ${context.pageNumber}/${context.pagesCount}', style: const pw.TextStyle(fontSize: 7)),
    ],
  );
}
