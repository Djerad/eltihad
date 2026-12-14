import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// DejaVu Sans (bundled as an asset — the pdf package's built-in fonts
/// don't cover accented French characters). Shared by every PDF builder
/// so the font bytes are only loaded/parsed once per document.
Future<pw.ThemeData> loadAppPdfTheme() async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/DejaVuSans.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/DejaVuSans-Bold.ttf'));
  return pw.ThemeData.withFont(base: regular, bold: bold);
}

/// Cooperative logo (same bundled asset as [AppLogo] in core/widgets),
/// embedded in the Facture/Bon de livraison/Avoir PDF header.
Future<pw.MemoryImage> loadAppLogo() async {
  final bytes = await rootBundle.load('assets/images/logo.png');
  return pw.MemoryImage(bytes.buffer.asUint8List());
}
