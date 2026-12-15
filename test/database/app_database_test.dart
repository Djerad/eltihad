import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/database/seed_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('creates all 23 tables with schema version 3', () async {
    expect(db.schemaVersion, 3);

    final tableNames = db.allTables.map((t) => t.actualTableName).toSet();
    expect(tableNames, {
      'users',
      'settings',
      'tax_brackets',
      'eleveurs',
      'clients',
      'fournisseurs',
      'laiteries',
      'produits',
      'produit_unites',
      'stock_movements',
      'documents',
      'document_lines',
      'numbering',
      'milk_collections',
      'milk_deliveries',
      'milk_statements',
      'tiers_movements',
      'cash_movements',
      'expense_categories',
      'expenses',
      'audit_log',
      'bank_transfer_exports',
      'bank_transfer_export_lines',
    });
  });

  test('eleveurs rib/compte_type are nullable (bank info is optional)', () async {
    final id = await db.into(db.eleveurs).insert(
          EleveursCompanion.insert(code: 'ELV-NO-RIB', nom: 'Sans RIB'),
        );
    final eleveur = await (db.select(db.eleveurs)..where((e) => e.id.equals(id))).getSingle();
    expect(eleveur.rib, isNull);
    expect(eleveur.compteType, isNull);
  });

  test('can insert and read back a user', () async {
    final id = await db.into(db.users).insert(
          UsersCompanion.insert(
            username: 'admin',
            passwordHash: 'hash',
            fullName: 'Administrateur',
            role: 'ADMIN',
          ),
        );

    final user = await (db.select(db.users)..where((u) => u.id.equals(id))).getSingle();
    expect(user.username, 'admin');
    expect(user.role, 'ADMIN');
    expect(user.active, isTrue);
  });

  group('v1 -> v2 migration (bank transfer feature)', () {
    test('adds rib/compte_type and the new tables without losing existing eleveurs rows', () async {
      // Simulates a real v1 database (pre-dating this feature): only the
      // old eleveurs columns, no bank-transfer tables, user_version = 1.
      final oldDb = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute('''
              CREATE TABLE eleveurs (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                code TEXT NOT NULL UNIQUE,
                nom TEXT NOT NULL,
                prenom TEXT NULL,
                carte_fellah TEXT NULL,
                nif TEXT NULL,
                article TEXT NULL,
                telephone TEXT NULL,
                adresse TEXT NULL,
                active INTEGER NOT NULL DEFAULT 1
              );
            ''');
            raw.execute('''
              INSERT INTO eleveurs (code, nom, prenom) VALUES ('ELV-OLD', 'Ancien', 'Éleveur');
            ''');
            raw.execute('PRAGMA user_version = 1;');
          },
        ),
      );

      final migrated = await (oldDb.select(oldDb.eleveurs)..where((e) => e.code.equals('ELV-OLD'))).getSingle();
      expect(migrated.nom, 'Ancien');
      expect(migrated.rib, isNull);
      expect(migrated.compteType, isNull);

      expect(await oldDb.select(oldDb.bankTransferExports).get(), isEmpty);
      expect(await oldDb.select(oldDb.bankTransferExportLines).get(), isEmpty);

      await oldDb.close();
    });
  });

  group('seedDemoData', () {
    test('inserts 5 breeders, 5 clients and 6 products', () async {
      await seedDemoData(db);

      expect(await db.select(db.eleveurs).get(), hasLength(5));
      expect(await db.select(db.clients).get(), hasLength(5));
      expect(await db.select(db.produits).get(), hasLength(6));
    });

    test('is idempotent (does not duplicate on a second call)', () async {
      await seedDemoData(db);
      await seedDemoData(db);

      expect(await db.select(db.eleveurs).get(), hasLength(5));
    });
  });
}
