// Smoke test: the 80mm ticket PDF (font asset loading + layout) must not
// throw and must produce a real PDF.

import 'package:etahadi/core/pdf/milk_ticket_pdf.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('fr_FR'));

  test('buildMilkTicketPdf produces a non-empty PDF', () async {
    final statement = MilkStatement(
      id: 1,
      eleveurId: 1,
      periodStart: DateTime(2026, 3, 1),
      periodEnd: DateTime(2026, 3, 31),
      totalLitres: 620,
      montantLait: 2790000,
      primes: 50000,
      deductionAliments: 80000,
      net: 2760000,
      statut: 'VALIDATED',
    );

    final bytes = await buildMilkTicketPdf(
      statement: statement,
      eleveurNom: 'Bentaleb Ahmed',
      coopSettings: const {'coop_nom': 'ET-TAHADI', 'coop_adresse': 'Oum El Adhaim'},
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
