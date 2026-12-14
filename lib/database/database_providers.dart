import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The single [AppDatabase] instance for the whole app. It is created in
/// `main()` (so startup can seed demo data before `runApp`) and injected
/// here via `ProviderScope(overrides: ...)`.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('databaseProvider must be overridden in main()');
});
