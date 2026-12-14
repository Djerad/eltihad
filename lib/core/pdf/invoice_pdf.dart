import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../database/app_database.dart';
import '../../database/settings_keys.dart';
import '../calculations/amount_in_words.dart';
import 'pdf_fonts.dart';

final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);
final _qtyFormat = NumberFormat.decimalPattern('fr_FR');
final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

String _title(String type) {
  switch (type) {
    case 'FACTURE':
      return 'FACTURE';
    case 'BL':
      return 'BON DE LIVRAISON';
    case 'AVOIR':
      return 'AVOIR';
    default:
      return type;
  }
}

/// Builds the A4 PDF for a sale document (Facture/BL/Avoir), per CLAUDE.md
/// Phase 3: full coop/client header, lines, HT/TVA/Timbre/TTC, amount in
/// words, vehicle/driver, and "Reçu par" / "Cachet et signature" boxes.
Future<Uint8List> buildDocumentPdf({
  required Document document,
  required List<DocumentLine> lines,
  required Client client,
  required Map<String, String> coopSettings,
  String? cancelledReference,
}) async {
  final pdf = pw.Document(theme: await loadAppPdfTheme());
  final logo = await loadAppLogo();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      header: (context) => _header(document, coopSettings, cancelledReference, logo),
      footer: (context) => _footer(context),
      build: (context) => [
        pw.SizedBox(height: 12),
        _clientBox(document, client),
        pw.SizedBox(height: 12),
        if ((document.vehiculeMatricule ?? '').isNotEmpty || (document.chauffeur ?? '').isNotEmpty)
          _vehiculeRow(document),
        pw.SizedBox(height: 12),
        _linesTable(lines),
        pw.SizedBox(height: 8),
        _totalsBlock(document),
        pw.SizedBox(height: 16),
        _amountInWords(document),
        pw.SizedBox(height: 28),
        _signatureBoxes(),
      ],
    ),
  );

  return pdf.save();
}

Future<void> printDocument({
  required Document document,
  required List<DocumentLine> lines,
  required Client client,
  required Map<String, String> coopSettings,
  String? cancelledReference,
}) async {
  final bytes = await buildDocumentPdf(
    document: document,
    lines: lines,
    client: client,
    coopSettings: coopSettings,
    cancelledReference: cancelledReference,
  );
  await Printing.layoutPdf(
    onLayout: (format) async => bytes,
    name: '${_title(document.type)}_${document.numero ?? 'brouillon'}_${document.annee}',
  );
}

pw.Widget _header(
  Document document,
  Map<String, String> settings,
  String? cancelledReference,
  pw.MemoryImage logo,
) {
  final nom = settings[SettingsKeys.nom] ?? '';
  final adresse = settings[SettingsKeys.adresse] ?? '';
  final telephone = settings[SettingsKeys.telephone] ?? '';
  final nif = settings[SettingsKeys.nif] ?? '';
  final nis = settings[SettingsKeys.nis] ?? '';
  final article = settings[SettingsKeys.article] ?? '';
  final rib = settings[SettingsKeys.ribCpa] ?? '';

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
                if (rib.isNotEmpty) pw.Text('RIB CPA : $rib', style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(_title(document.type), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.Text(
                  document.numero == null ? 'Brouillon' : 'N° ${document.numero}/${document.annee}',
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Text('Date : ${_dateFormat.format(document.date)}', style: const pw.TextStyle(fontSize: 10)),
                if (cancelledReference != null)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 4),
                    child: pw.Text('Annule la facture $cancelledReference', style: const pw.TextStyle(fontSize: 9)),
                  ),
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

pw.Widget _clientBox(Document document, Client client) {
  final details = <String>[
    if ((client.carteFellah ?? '').isNotEmpty) 'Carte Fellah : ${client.carteFellah}',
    if ((client.nif ?? '').isNotEmpty) 'NIF : ${client.nif}',
    if ((client.nis ?? '').isNotEmpty) 'NIS : ${client.nis}',
    if ((client.article ?? '').isNotEmpty) 'N° Article : ${client.article}',
  ];

  return pw.Container(
    padding: const pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Client', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
              pw.Text(client.nom, style: const pw.TextStyle(fontSize: 11)),
              if ((client.adresse ?? '').isNotEmpty) pw.Text(client.adresse!, style: const pw.TextStyle(fontSize: 9)),
              if ((client.telephone ?? '').isNotEmpty)
                pw.Text('Tél : ${client.telephone}', style: const pw.TextStyle(fontSize: 9)),
            ],
          ),
        ),
        if (details.isNotEmpty)
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [for (final d in details) pw.Text(d, style: const pw.TextStyle(fontSize: 9))],
            ),
          ),
        pw.Expanded(
          child: pw.Align(
            alignment: pw.Alignment.topRight,
            child: pw.Text('Mode de paiement : ${document.paymentMode ?? '-'}', style: const pw.TextStyle(fontSize: 9)),
          ),
        ),
      ],
    ),
  );
}

pw.Widget _vehiculeRow(Document document) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Row(
      children: [
        if ((document.vehiculeMatricule ?? '').isNotEmpty)
          pw.Text('Véhicule : ${document.vehiculeMatricule}', style: const pw.TextStyle(fontSize: 9)),
        pw.SizedBox(width: 16),
        if ((document.chauffeur ?? '').isNotEmpty)
          pw.Text('Chauffeur : ${document.chauffeur}', style: const pw.TextStyle(fontSize: 9)),
      ],
    ),
  );
}

pw.Widget _linesTable(List<DocumentLine> lines) {
  return pw.TableHelper.fromTextArray(
    headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
    cellStyle: const pw.TextStyle(fontSize: 9),
    headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFE8F0E8)),
    cellAlignments: const {
      0: pw.Alignment.centerLeft,
      1: pw.Alignment.centerRight,
      2: pw.Alignment.centerRight,
      3: pw.Alignment.centerRight,
      4: pw.Alignment.centerRight,
    },
    headers: const ['Désignation', 'Quantité', 'Prix unitaire', 'TVA', 'Total HT'],
    data: [
      for (final line in lines)
        [
          line.designation,
          _qtyFormat.format(line.quantite),
          _amountFormat.format(line.prixUnitaire / 100),
          '${(line.tvaRate * 100).toStringAsFixed(0)} %',
          _amountFormat.format(line.totalHt / 100),
        ],
    ],
  );
}

pw.Widget _totalsBlock(Document document) {
  final rows = <List<String>>[
    ['Total HT', _amountFormat.format(document.totalHt / 100)],
    ['Total TVA', _amountFormat.format(document.totalTva / 100)],
    if (document.timbre > 0) ['Droit de timbre', _amountFormat.format(document.timbre / 100)],
    ['Total TTC', _amountFormat.format(document.totalTtc / 100)],
  ];

  return pw.Align(
    alignment: pw.Alignment.centerRight,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        for (final row in rows)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 1),
            child: pw.Row(
              children: [
                pw.SizedBox(
                  width: 110,
                  child: pw.Text(
                    row[0],
                    textAlign: pw.TextAlign.right,
                    style: pw.TextStyle(
                      fontSize: row[0] == 'Total TTC' ? 11 : 9,
                      fontWeight: row[0] == 'Total TTC' ? pw.FontWeight.bold : pw.FontWeight.normal,
                    ),
                  ),
                ),
                pw.SizedBox(width: 10),
                pw.SizedBox(
                  width: 90,
                  child: pw.Text(
                    row[1],
                    textAlign: pw.TextAlign.right,
                    style: pw.TextStyle(
                      fontSize: row[0] == 'Total TTC' ? 11 : 9,
                      fontWeight: row[0] == 'Total TTC' ? pw.FontWeight.bold : pw.FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

pw.Widget _amountInWords(Document document) {
  final words = amountInWordsDzd(document.totalTtc);
  final label = document.type == 'BL' ? 'le présent bon' : 'la présente facture';
  // No italic style here: the pdf package falls back to a non-Unicode
  // Helvetica-Oblique for italics (the registered DejaVu font has no
  // italic variant), which would break the French accents in this text.
  return pw.Text('Arrêté $label à la somme de : $words.', style: const pw.TextStyle(fontSize: 9));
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
    children: [box('Reçu par'), pw.SizedBox(width: 16), box('Cachet et signature')],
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
