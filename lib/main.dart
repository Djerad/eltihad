import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';
import 'database/app_database.dart';
import 'database/database_providers.dart';
import 'database/seed_data.dart';
import 'features/backup/backup_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await initializeDateFormatting('ar');

  final isDesktop = !kIsWeb && (Platform.isWindows || Platform.isLinux);

  // The shipped app targets Windows only; Linux is just for local dev.
  if (isDesktop) {
    await windowManager.ensureInitialized();
    const windowOptions = WindowOptions(
      minimumSize: Size(1024, 640),
      title: 'ET-TAHADI',
    );
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.maximize();
      await windowManager.show();
    });
  }

  final database = AppDatabase();
  if (kDebugMode) {
    await seedDemoData(database);
  } else {
    // Every build needs at least the default admin account, settings
    // and tax brackets to be usable — only the demo business records
    // above are debug-only (see CLAUDE.md "Seed demo data... in debug
    // mode").
    await seedEssentialData(database);
  }

  // "Daily at app start" (CLAUDE.md Backup & Restore): at most once a
  // day, never blocks/crashes startup on failure (see
  // BackupService.runAutoBackupIfDue).
  await BackupService(database).runAutoBackupIfDue();

  if (isDesktop) {
    await windowManager.setPreventClose(true);
    windowManager.addListener(_AutoBackupOnCloseListener(database));
  }

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: const EttahadiApp(),
    ),
  );
}

/// "... or at app close" (CLAUDE.md): a second chance at the daily
/// automatic backup if it hasn't run yet today when the user quits.
class _AutoBackupOnCloseListener with WindowListener {
  _AutoBackupOnCloseListener(this._database);

  final AppDatabase _database;

  @override
  void onWindowClose() {
    unawaited(_closeAfterBackup());
  }

  Future<void> _closeAfterBackup() async {
    try {
      await BackupService(_database).runAutoBackupIfDue();
    } finally {
      await windowManager.destroy();
    }
  }
}
