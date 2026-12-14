// Smoke test for Phase 1: login gate, sidebar navigation once logged in,
// a real CRUD screen (Éleveurs) showing seeded data, and logout returning
// to the login screen.

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:etahadi/app.dart';
import 'package:etahadi/core/strings/app_strings.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/database/database_providers.dart';
import 'package:etahadi/database/seed_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
  });

  testWidgets('logs in, navigates the sidebar, and logs out', (tester) async {
    // Match the app's "Medium" breakpoint window size (see CLAUDE.md
    // "Responsive rules") instead of the tiny default test surface.
    // devicePixelRatio must be set too: the test default (3.0) would
    // otherwise shrink the logical size below the Compact breakpoint.
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // closeStreamsSynchronously avoids a known drift/flutter_test
    // interaction: by default drift keeps a watched query's cache alive
    // for one event-loop turn via a real Timer after the last listener
    // detaches, which flutter_test's strict "no pending timers" check
    // flags as a leak when the widget tree is torn down at test end.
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

    // Login screen is shown first (app language defaults to French).
    const strings = AppStrings(false);
    expect(find.text(strings.appName), findsOneWidget);

    // Wrong password is rejected.
    await tester.enterText(find.widgetWithText(TextField, 'Identifiant'), 'admin');
    await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'wrong');
    await tester.tap(find.text('Connexion'));
    await tester.pumpAndSettle();
    expect(find.text('Identifiant ou mot de passe incorrect.'), findsOneWidget);

    // Correct password (seeded default admin account) logs in.
    await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'admin123');
    await tester.tap(find.text('Connexion'));
    await tester.pumpAndSettle();

    // Default page is the dashboard.
    expect(find.text(strings.navDashboard), findsWidgets);

    // Navigate to "Éleveurs": it is now a real CRUD screen showing seeded
    // data, not the Phase 0 placeholder.
    await tester.tap(find.text(strings.navEleveurs));
    await tester.pumpAndSettle();
    expect(find.text('Bentaleb'), findsOneWidget);
    expect(find.text(strings.comingSoon), findsNothing);

    // Logout returns to the login screen.
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(find.text(strings.appName), findsOneWidget);
  });
}
