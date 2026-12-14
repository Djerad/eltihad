// Smoke test: the PDF pipeline (font asset loading + layout) must not
// throw and must produce a real PDF for each document type.

import 'package:etahadi/core/pdf/invoice_pdf.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('fr_FR'));

  final document = Document(
    id: 1,
    type: 'FACTURE',
    numero: 12,
    annee: 2026,
    date: DateTime(2026, 3, 1),
    tiersType: 'CLIENT',
    tiersId: 1,
    statut: 'VALIDATED',
    paymentMode: 'Espèces',
    totalHt: 320000,
    totalTva: 60800,
    timbre: 3808,
    totalTtc: 384608,
    vehiculeMatricule: '16-123-456',
    chauffeur: 'Ahmed B.',
    createdBy: 1,
  );

  final lines = [
    const DocumentLine(
      id: 1,
      documentId: 1,
      produitId: 1,
      designation: 'Son de blé',
      quantite: 10,
      prixUnitaire: 32000,
      tvaRate: 0.19,
      totalHt: 320000,
    ),
  ];

  const client = Client(id: 1, code: 'CLI-001', nom: 'Ferme El Baraka', carteFellah: '12345', nif: '00112233');

  test('buildDocumentPdf produces a non-empty PDF for a Facture', () async {
    final bytes = await buildDocumentPdf(
      document: document,
      lines: lines,
      client: client,
      coopSettings: const {'coop_nom': 'ET-TAHADI', 'coop_adresse': 'Oum El Adhaim'},
    );
    expect(bytes, isNotEmpty);
    // %PDF is the standard PDF file signature.
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('buildDocumentPdf renders a BL without throwing', () async {
    final bl = Document(
      id: 2,
      type: 'BL',
      numero: null,
      annee: 2026,
      date: DateTime(2026, 3, 1),
      tiersType: 'CLIENT',
      tiersId: 1,
      statut: 'DRAFT',
      paymentMode: 'Crédit',
      totalHt: 320000,
      totalTva: 60800,
      timbre: 0,
      totalTtc: 380800,
      createdBy: 1,
    );
    final bytes = await buildDocumentPdf(document: bl, lines: lines, client: client, coopSettings: const {});
    expect(bytes, isNotEmpty);
  });

  test('buildDocumentPdf renders an Avoir with a cancelled-reference note', () async {
    final avoir = Document(
      id: 3,
      type: 'AVOIR',
      numero: 1,
      annee: 2026,
      date: DateTime(2026, 3, 5),
      tiersType: 'CLIENT',
      tiersId: 1,
      statut: 'VALIDATED',
      paymentMode: 'Crédit',
      totalHt: 320000,
      totalTva: 60800,
      timbre: 0,
      totalTtc: 380800,
      avoirOfId: 1,
      createdBy: 1,
    );
    final bytes = await buildDocumentPdf(
      document: avoir,
      lines: lines,
      client: client,
      coopSettings: const {},
      cancelledReference: '12/2026',
    );
    expect(bytes, isNotEmpty);
  });
}
