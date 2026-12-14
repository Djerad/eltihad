import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'backup_service.dart';

final backupServiceProvider = Provider<BackupService>((ref) => BackupService(ref.watch(databaseProvider)));

final backupListProvider = FutureProvider.family<List<BackupInfo>, String>(
  (ref, folder) => ref.watch(backupServiceProvider).listBackups(folder),
);

/// All audit log entries, newest first. Joined with the username in the
/// UI (the `users` table is tiny — a client-side lookup is simpler than a
/// SQL join here).
final auditLogProvider = StreamProvider<List<AuditLogData>>((ref) {
  final db = ref.watch(databaseProvider);
  final query = db.select(db.auditLog)..orderBy([(a) => OrderingTerm.desc(a.createdAt)]);
  return query.watch();
});
