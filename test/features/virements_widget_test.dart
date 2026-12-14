// Widget-level smoke tests for the "Virements bancaires" feature: RIB
// entry/validation on the breeder form, and the Virements screen itself
// at the three window sizes CLAUDE.md's responsive rules call out
// (1024x640, 1366x768, 1920x1080) — flutter_test fails a test on any
// uncaught FlutterError, which is exactly what a RenderFlex overflow
// throws, so this doubles as an overflow check at each breakpoint.

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:etahadi/app.dart';
import 'package:etahadi/core/strings/app_strings.dart';
import 'package:etahadi/core/widgets/app_sidebar.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/database/database_providers.dart';
import 'package:etahadi/database/seed_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

const _strings = AppStrings(false);
const _compactMaxWidth = 1200; // keep in sync with Responsive.compactMax

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
  });

  Future<AppDatabase> bootApp(WidgetTester tester, {required Size size}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(
      DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
    );
    addTearDown(database.close);
    await seedDemoData(database);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const EttahadiApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Identifiant'), 'admin');
    await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'admin123');
    await tester.tap(find.text('Connexion'));
    await tester.pumpAndSettle();

    return database;
  }

  /// Taps a sidebar item by its label. The sidebar shows text when
  /// extended (Medium/Large) but collapses to icon-only with a tooltip
  /// below the Compact breakpoint (see `AppSidebar`); either way the
  /// item can be scrolled out of the short window and must be scrolled
  /// into view first (it is a non-lazy `ListView`, so this still works).
  Future<void> tapNavItem(WidgetTester tester, String label, {required bool compact}) async {
    final finder = compact ? find.byTooltip(label) : find.text(label);
    await tester.scrollUntilVisible(
      finder,
      60,
      scrollable: find.descendant(of: find.byType(AppSidebar), matching: find.byType(Scrollable)).first,
    );
    // scrollUntilVisible stops as soon as the item exists in the tree,
    // which can leave it clipped right at the viewport's edge — nudge it
    // fully into view (and hit-testable) before tapping.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a breeder can get a valid RIB, and an invalid RIB is rejected by the form', (tester) async {
    await bootApp(tester, size: const Size(1366, 768));
    await tapNavItem(tester, _strings.navEleveurs, compact: false);

    // Open the first seeded breeder's edit dialog.
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    final ribField = find.widgetWithText(TextFormField, _strings.eleveursFieldRib);
    expect(ribField, findsOneWidget);

    // Invalid: too short -> form refuses to close.
    await tester.enterText(ribField, '12345');
    await tester.tap(find.text(_strings.save));
    await tester.pumpAndSettle();
    expect(find.text(_strings.eleveursRibInvalid), findsOneWidget);

    // Valid 20-digit RIB -> dialog closes and the list is updated.
    await tester.enterText(ribField, '00123456789012345678');
    await tester.tap(find.text(_strings.save));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining('5678'), findsOneWidget); // masked last-4-digits cell
  });

  for (final size in [
    const Size(1024, 640), // Compact
    const Size(1366, 768), // Medium
    const Size(1920, 1080), // Large
  ]) {
    testWidgets('Virements screen renders with no overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      await bootApp(tester, size: size);
      final compact = size.width < _compactMaxWidth;

      await tapNavItem(tester, _strings.navVirements, compact: compact);

      expect(find.text(_strings.virementsTabExport), findsOneWidget);
      expect(find.text(_strings.virementsCardTotalBeneficiaries), findsOneWidget);

      await tester.tap(find.text(_strings.virementsTabHistory));
      await tester.pumpAndSettle();
      expect(find.text(_strings.virementsNoExport), findsOneWidget);
    });
  }
}
