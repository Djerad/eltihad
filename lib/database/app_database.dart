import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/audit_log.dart';
import 'tables/bank_transfers.dart';
import 'tables/caisse.dart';
import 'tables/clients.dart';
import 'tables/depenses.dart';
import 'tables/documents.dart';
import 'tables/eleveurs.dart';
import 'tables/fournisseurs.dart';
import 'tables/lait.dart';
import 'tables/laiteries.dart';
import 'tables/produits.dart';
import 'tables/settings.dart';
import 'tables/stock_movements.dart';
import 'tables/tax_brackets.dart';
import 'tables/tiers_movements.dart';
import 'tables/users.dart';

part 'app_database.g.dart';

/// The single local SQLite database for ET-TAHADI.
///
/// Pass [executor] to use an in-memory/test database; omit it to use the
/// real file stored in the app's documents folder.
@DriftDatabase(
  tables: [
    Users,
    Settings,
    TaxBrackets,
    Eleveurs,
    Clients,
    Fournisseurs,
    Laiteries,
    Produits,
    StockMovements,
    Documents,
    DocumentLines,
    Numbering,
    MilkCollections,
    MilkDeliveries,
    MilkStatements,
    TiersMovements,
    CashMovements,
    ExpenseCategories,
    Expenses,
    AuditLog,
    BankTransferExports,
    BankTransferExportLines,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  /// v1 -> v2 (bank transfer feature): adds `rib`/`compte_type` to
  /// `eleveurs` (nullable, so existing breeders are left untouched — see
  /// the feature's migration note) and creates the two new bank-transfer
  /// tables. v1 databases never shipped to a client, but this keeps the
  /// upgrade path explicit and tested rather than relying on Drift's
  /// default (which would wipe the database).
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(eleveurs, eleveurs.rib);
            await m.addColumn(eleveurs, eleveurs.compteType);
            await m.createTable(bankTransferExports);
            await m.createTable(bankTransferExportLines);
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = await resolveDatabaseFile();
    return NativeDatabase.createInBackground(file);
  });
}

/// The app's data folder (`<documents>/ETTAHADI`), created if needed.
/// Shared with [BackupService] so backup/restore and the live connection
/// never disagree about where the database (and its sibling `files/`
/// folder for backup assets) live.
Future<Directory> resolveAppDataDirectory() async {
  final dir = await getApplicationDocumentsDirectory();
  final dataFolder = Directory(p.join(dir.path, 'ETTAHADI'));
  if (!dataFolder.existsSync()) {
    dataFolder.createSync(recursive: true);
  }
  return dataFolder;
}

Future<File> resolveDatabaseFile() async {
  final dataFolder = await resolveAppDataDirectory();
  return File(p.join(dataFolder.path, 'ettahadi.sqlite'));
}
