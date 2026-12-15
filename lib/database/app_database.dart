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
import 'tables/produit_unites.dart';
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
    ProduitUnites,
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
  int get schemaVersion => 3;

  /// v1 -> v2 (bank transfer feature): adds `rib`/`compte_type` to
  /// `eleveurs` (nullable, so existing breeders are left untouched — see
  /// the feature's migration note) and creates the two new bank-transfer
  /// tables. v1 databases never shipped to a client, but this keeps the
  /// upgrade path explicit and tested rather than relying on Drift's
  /// default (which would wipe the database).
  ///
  /// v2 -> v3 (whole-dinar storage): every money column switches from
  /// integer centimes to integer whole dinars (DA) — the cooperative never
  /// deals in fractional DA, so the extra precision was unused. Existing
  /// values are rescaled with `ROUND(col / 100.0)` (rounded, not
  /// truncated, so no money is silently lost) rather than reseeded, in
  /// case a client install already has real data. Also creates
  /// `produit_unites`, the new configurable list of product units.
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
          if (from < 3) {
            await m.createTable(produitUnites);
            final existingTables = (await customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table'",
            ).get())
                .map((row) => row.read<String>('name'))
                .toSet();
            // Defensive: a genuine v1/v2 install always has every one of
            // these tables (they're part of the original schema), but a
            // database that was only partially migrated in a test fixture
            // might not — skip rather than fail on a missing table.
            for (final entry in _centimesToWholeDinarsStatements) {
              if (existingTables.contains(entry.table)) {
                await customStatement(entry.sql);
              }
            }
          }
        },
      );
}

/// Rescales every pre-v3 centime-scaled money column (and the two
/// centime-scaled milk-price `settings` rows) to whole dinars. See the v2
/// -> v3 migration note above.
const _centimesToWholeDinarsStatements = [
  (table: 'produits', sql: 'UPDATE produits SET prix_achat = ROUND(prix_achat / 100.0), prix_vente = ROUND(prix_vente / 100.0);'),
  (
    table: 'documents',
    sql: 'UPDATE documents SET total_ht = ROUND(total_ht / 100.0), total_tva = ROUND(total_tva / 100.0), '
        'timbre = ROUND(timbre / 100.0), total_ttc = ROUND(total_ttc / 100.0);',
  ),
  (
    table: 'document_lines',
    sql: 'UPDATE document_lines SET prix_unitaire = ROUND(prix_unitaire / 100.0), total_ht = ROUND(total_ht / 100.0);',
  ),
  (table: 'milk_collections', sql: 'UPDATE milk_collections SET prix_unitaire = ROUND(prix_unitaire / 100.0);'),
  (table: 'milk_deliveries', sql: 'UPDATE milk_deliveries SET prix_unitaire = ROUND(prix_unitaire / 100.0);'),
  (
    table: 'milk_statements',
    sql: 'UPDATE milk_statements SET montant_lait = ROUND(montant_lait / 100.0), primes = ROUND(primes / 100.0), '
        'deduction_aliments = ROUND(deduction_aliments / 100.0), net = ROUND(net / 100.0);',
  ),
  (table: 'tiers_movements', sql: 'UPDATE tiers_movements SET debit = ROUND(debit / 100.0), credit = ROUND(credit / 100.0);'),
  (table: 'cash_movements', sql: 'UPDATE cash_movements SET montant = ROUND(montant / 100.0);'),
  (table: 'expenses', sql: 'UPDATE expenses SET montant = ROUND(montant / 100.0);'),
  // max_amount is nullable; ROUND(NULL / 100.0) is safely NULL in SQLite.
  (
    table: 'tax_brackets',
    sql: 'UPDATE tax_brackets SET min_amount = ROUND(min_amount / 100.0), max_amount = ROUND(max_amount / 100.0);',
  ),
  (table: 'bank_transfer_exports', sql: 'UPDATE bank_transfer_exports SET total_amount = ROUND(total_amount / 100.0);'),
  (table: 'bank_transfer_export_lines', sql: 'UPDATE bank_transfer_export_lines SET montant = ROUND(montant / 100.0);'),
  (
    table: 'settings',
    sql: "UPDATE settings SET value = CAST(ROUND(CAST(value AS REAL) / 100.0) AS TEXT) "
        "WHERE key IN ('lait_prix_base', 'lait_prix_subventionne');",
  ),
];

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
