import 'package:flutter/widgets.dart';

/// Breakpoints for the three screen sizes the app must support, from small
/// laptops to large monitors (see CLAUDE.md "Responsive rules").
enum ScreenSize { compact, medium, large }

class Responsive {
  Responsive._();

  static const double compactMax = 1200;
  static const double mediumMax = 1600;
  static const double maxContentWidth = 1800;

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return sizeForWidth(width);
  }

  static ScreenSize sizeForWidth(double width) {
    if (width < compactMax) return ScreenSize.compact;
    if (width < mediumMax) return ScreenSize.medium;
    return ScreenSize.large;
  }

  /// Number of columns to use in a form, per CLAUDE.md responsive rules.
  static int formColumns(ScreenSize size) {
    switch (size) {
      case ScreenSize.compact:
        return 1;
      case ScreenSize.medium:
        return 2;
      case ScreenSize.large:
        return 3;
    }
  }

  /// Number of dashboard cards per row.
  static int dashboardCardsPerRow(ScreenSize size) {
    switch (size) {
      case ScreenSize.compact:
        return 2;
      case ScreenSize.medium:
        return 3;
      case ScreenSize.large:
        return 4;
    }
  }

  static bool isCompact(BuildContext context) => of(context) == ScreenSize.compact;
}
