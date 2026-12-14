import 'package:flutter/material.dart';

/// Cooperative logo (bundled asset, see assets/images/logo.png), shown
/// consistently across the app: sidebar, login screen, dashboard, and the
/// Facture/Bon de livraison PDFs (see [loadAppLogo] in core/pdf/pdf_fonts.dart).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  final double size;

  static const assetPath = 'assets/images/logo.png';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
