// Service-layer tests for Phase 7: backup (.etb format + manifest),
// restore (checksum/schema guards, mandatory safety backup, record-count
// round trip — the explicit CLAUDE.md requirement), auto-backup
// scheduling/pruning, and the all-tables Excel export.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/database/settings_keys.dart';
import 'package:etahadi/features/backup/backup_service.dart';
import 'package:excel/excel.dart' as xl;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BackupService service;
  late Directory tempDir;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    service = BackupService(db);
    tempDir = await Directory.systemTemp.createTemp('etb_test_');
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('createBackupAt', () {
    test('produces a .etb with database.sqlite, manifest.json and correct record counts', () async {
      await _seedSpread(db);

      final file = await service.createBackupAt(folder: tempDir.path, type: 'MANUEL');
      expect(file.path, endsWith('.etb'));
      expect(await file.exists(), isTrue);

      final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
      expect(archive.findFile('database.sqlite'), isNotNull);
      final manifestFile = archive.findFile('manifest.json');
      expect(manifestFile, isNotNull);

      final manifest = jsonDecode(utf8.decode(manifestFile!.content as List<int>)) as Map<String, dynamic>;
      expect(manifest['type'], 'MANUEL');
      expect(manifest['user'], 'system'); // no actingUser passed here
      final counts = Map<String, int>.from(manifest['recordCounts'] as Map);
      expect(counts['eleveurs'], 2);
      expect(counts['clients'], 1);
      expect(counts['produits'], 1);

      // Checksum matches the embedded database.sqlite bytes.
      final dbBytes = archive.findFile('database.sqlite')!.content as List<int>;
      final checksum = sha256.convert(dbBytes).toString();
      expect(manifest['checksum'], checksum);
    });

    test('CAISSIER cannot create a backup, GERANT can', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      expect(
        () => service.createBackupAt(folder: tempDir.path, actingUser: caissier, type: 'MANUEL'),
        throwsA(isA<StateError>()),
      );

      final gerant = await _seedUser(db, role: 'GERANT');
      final file = await service.createBackupAt(folder: tempDir.path, actingUser: gerant, type: 'MANUEL');
      expect(await file.exists(), isTrue);
    });
  });

  group('restore', () {
    test('backup -> restore -> all record counts identical', () async {
      await _seedSpread(db);
      final admin = await _seedUser(db, role: 'ADMIN', password: 'admin123');
      final beforeCounts = await _realCounts(db);

      final backupFile = await service.createBackupAt(folder: tempDir.path, actingUser: admin, type: 'MANUEL');

      // A separate "live" database/file, standing in for the real app
      // database that restore() will overwrite.
      final targetFile = File('${tempDir.path}/live.sqlite');
      final liveDb = AppDatabase(NativeDatabase(targetFile));
      await liveDb.into(liveDb.users).insert(
            UsersCompanion.insert(
              id: Value(admin.id),
              username: admin.username,
              passwordHash: admin.passwordHash,
              fullName: admin.fullName,
              role: admin.role,
            ),
          );
      final liveAdmin = await (liveDb.select(liveDb.users)..where((u) => u.id.equals(admin.id))).getSingle();
      await liveDb.close();

      final restoreService = BackupService(AppDatabase(NativeDatabase(targetFile)));
      await restoreService.restore(
        actingUser: liveAdmin,
        etbPath: backupFile.path,
        adminPassword: 'admin123',
        targetDbFile: targetFile,
        restartApp: () async {},
      );

      final reopened = AppDatabase(NativeDatabase(targetFile));
      final afterCounts = await _realCounts(reopened);
      await reopened.close();

      for (final table in beforeCounts.keys) {
        expect(afterCounts[table], beforeCounts[table], reason: 'mismatch in table "$table"');
      }
    });

    test('creates a safety backup of the pre-restore data before replacing it', () async {
      await _seedSpread(db);
      final admin = await _seedUser(db, role: 'ADMIN', password: 'admin123');
      final backupFile = await service.createBackupAt(folder: tempDir.path, actingUser: admin, type: 'MANUEL');

      final targetFile = File('${tempDir.path}/live.sqlite');
      final liveDb = AppDatabase(NativeDatabase(targetFile));
      await liveDb.into(liveDb.users).insert(
            UsersCompanion.insert(
              id: Value(admin.id),
              username: admin.username,
              passwordHash: admin.passwordHash,
              fullName: admin.fullName,
              role: admin.role,
            ),
          );
      await liveDb.close();

      final restoreService = BackupService(AppDatabase(NativeDatabase(targetFile)));
      await restoreService.restore(
        actingUser: admin,
        etbPath: backupFile.path,
        adminPassword: 'admin123',
        targetDbFile: targetFile,
        restartApp: () async {},
      );

      final files = tempDir.listSync().whereType<File>().where((f) => f.path.endsWith('.etb')).toList();
      final safetyBackups = <File>[];
      for (final f in files) {
        final archive = ZipDecoder().decodeBytes(await f.readAsBytes());
        final manifest = jsonDecode(utf8.decode(archive.findFile('manifest.json')!.content as List<int>))
            as Map<String, dynamic>;
        if (manifest['type'] == 'SECURITE') safetyBackups.add(f);
      }
      expect(safetyBackups, isNotEmpty);
    });

    test('rejects a tampered (checksum mismatch) backup file', () async {
      await _seedSpread(db);
      final admin = await _seedUser(db, role: 'ADMIN', password: 'admin123');
      final backupFile = await service.createBackupAt(folder: tempDir.path, actingUser: admin, type: 'MANUEL');

      final archive = ZipDecoder().decodeBytes(await backupFile.readAsBytes());
      final dbFile = archive.findFile('database.sqlite')!;
      final tampered = List<int>.from(dbFile.content as List<int>)..[0] = (dbFile.content as List<int>)[0] ^ 0xFF;
      archive.addFile(ArchiveFile('database.sqlite', tampered.length, tampered));
      final tamperedPath = '${tempDir.path}/tampered.etb';
      await File(tamperedPath).writeAsBytes(ZipEncoder().encode(archive)!);

      expect(
        () => service.restore(
          actingUser: admin,
          etbPath: tamperedPath,
          adminPassword: 'admin123',
          targetDbFile: File('${tempDir.path}/unused.sqlite'),
          restartApp: () async {},
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects a backup from a newer schema version', () async {
      await _seedSpread(db);
      final admin = await _seedUser(db, role: 'ADMIN', password: 'admin123');
      final backupFile = await service.createBackupAt(folder: tempDir.path, actingUser: admin, type: 'MANUEL');

      final archive = ZipDecoder().decodeBytes(await backupFile.readAsBytes());
      final manifest = jsonDecode(utf8.decode(archive.findFile('manifest.json')!.content as List<int>))
          as Map<String, dynamic>
        ..['schemaVersion'] = db.schemaVersion + 1;
      archive.addFile(ArchiveFile.string('manifest.json', jsonEncode(manifest)));
      final futurePath = '${tempDir.path}/future.etb';
      await File(futurePath).writeAsBytes(ZipEncoder().encode(archive)!);

      expect(
        () => service.restore(
          actingUser: admin,
          etbPath: futurePath,
          adminPassword: 'admin123',
          targetDbFile: File('${tempDir.path}/unused2.sqlite'),
          restartApp: () async {},
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects a GERANT, and rejects a wrong admin password', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final admin = await _seedUser(db, role: 'ADMIN', password: 'admin123');
      final backupFile = await service.createBackupAt(folder: tempDir.path, actingUser: admin, type: 'MANUEL');

      expect(
        () => service.restore(actingUser: gerant, etbPath: backupFile.path, adminPassword: 'x'),
        throwsA(isA<StateError>()),
      );
      expect(
        () => service.restore(actingUser: admin, etbPath: backupFile.path, adminPassword: 'wrong'),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('runAutoBackupIfDue', () {
    test('does nothing when disabled, creates one backup per day when enabled', () async {
      await _seedSpread(db);
      await db.into(db.settings).insert(
            SettingsCompanion.insert(key: SettingsKeys.backupFolder, value: Value(tempDir.path)),
          );

      await service.runAutoBackupIfDue();
      expect(tempDir.listSync().whereType<File>().where((f) => f.path.endsWith('.etb')), isEmpty);

      await db.into(db.settings).insertOnConflictUpdate(
            SettingsCompanion.insert(key: SettingsKeys.backupAutoEnabled, value: const Value('true')),
          );
      await service.runAutoBackupIfDue();
      final firstRunCount = tempDir.listSync().whereType<File>().where((f) => f.path.endsWith('.etb')).length;
      expect(firstRunCount, 1);

      // Second call the same day must not create another one.
      await service.runAutoBackupIfDue();
      final secondRunCount = tempDir.listSync().whereType<File>().where((f) => f.path.endsWith('.etb')).length;
      expect(secondRunCount, 1);
    });

    test('never throws even if the configured folder does not exist', () async {
      await db.into(db.settings).insert(
            SettingsCompanion.insert(key: SettingsKeys.backupAutoEnabled, value: const Value('true')),
          );
      await db.into(db.settings).insertOnConflictUpdate(
            SettingsCompanion.insert(key: SettingsKeys.backupFolder, value: const Value('/no/such/path')),
          );
      await service.runAutoBackupIfDue(); // must not throw
    });
  });

  group('backup pruning', () {
    test('keeps only the configured number of most recent backups', () async {
      await db.into(db.settings).insert(
            SettingsCompanion.insert(key: SettingsKeys.backupKeepCount, value: const Value('2')),
          );

      // Backup filenames only have minute resolution (CLAUDE.md's exact
      // format: "ettahadi_backup_YYYY-MM-DD_HH-mm.etb"), so creating
      // several in a tight test loop would collide on the same name.
      // Seed distinct fake-but-identically-named-pattern files with
      // explicit, spread-out modification times instead.
      final oldFiles = <File>[];
      for (var i = 0; i < 3; i++) {
        final file = File('${tempDir.path}/ettahadi_backup_2026-01-0${i + 1}_00-00.etb')..writeAsStringSync('x');
        await file.setLastModified(DateTime(2026, 1, i + 1));
        oldFiles.add(file);
      }

      // One real backup, newer than all the fake ones, triggers pruning.
      final newFile = await service.createBackupAt(folder: tempDir.path, type: 'MANUEL');

      final remaining = tempDir.listSync().whereType<File>().where((f) => f.path.endsWith('.etb')).toList();
      expect(remaining.length, 2);
      // The newest real backup and the single newest fake one survive;
      // the two oldest fakes are gone.
      expect(remaining.map((f) => f.path), contains(newFile.path));
      expect(remaining.map((f) => f.path), contains(oldFiles.last.path));
      expect(remaining.map((f) => f.path), isNot(contains(oldFiles.first.path)));
    });
  });

  group('exportAllDataToExcel', () {
    test('includes other user columns but excludes password_hash', () async {
      await _seedUser(db, role: 'GERANT');
      final admin = await _seedUser(db, role: 'ADMIN');

      final bytes = await service.exportAllDataToExcel(actingUser: admin);
      final workbook = xl.Excel.decodeBytes(bytes);
      final usersSheet = workbook.tables['users']!;
      final headers = usersSheet.rows.first.map((c) => c?.value.toString()).toList();

      expect(headers, contains('username'));
      expect(headers, contains('full_name'));
      expect(headers, isNot(contains('password_hash')));
    });

    test('CAISSIER cannot export', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      expect(() => service.exportAllDataToExcel(actingUser: caissier), throwsA(isA<StateError>()));
    });
  });

  group('detectRemovableDrives', () {
    test('returns an empty list on non-Windows platforms', () {
      expect(service.detectRemovableDrives(), isEmpty);
    });
  });
}

Future<void> _seedSpread(AppDatabase db) async {
  await db.into(db.eleveurs).insert(EleveursCompanion.insert(code: 'ELV-001', nom: 'Bentaleb'));
  await db.into(db.eleveurs).insert(EleveursCompanion.insert(code: 'ELV-002', nom: 'Cherif'));
  await db.into(db.clients).insert(ClientsCompanion.insert(code: 'CLI-001', nom: 'Ferme El Baraka'));
  await db.into(db.produits).insert(
        ProduitsCompanion.insert(
          code: 'PRD-001',
          designation: 'Son de blé',
          unite: 'Sac 50kg',
          prixAchat: 280000,
          prixVente: 320000,
          tvaRate: 0.19,
        ),
      );
}

Future<Map<String, int>> _realCounts(AppDatabase db) async {
  final counts = <String, int>{};
  for (final table in db.allTables) {
    final row = await db.customSelect('SELECT COUNT(*) AS c FROM "${table.actualTableName}"').getSingle();
    counts[table.actualTableName] = row.read<int>('c');
  }
  return counts;
}

Future<User> _seedUser(AppDatabase db, {required String role, String password = 'secret123'}) async {
  final id = await db.into(db.users).insert(
        UsersCompanion.insert(
          username: 'seed_${role.toLowerCase()}_${DateTime.now().microsecondsSinceEpoch}',
          passwordHash: BCrypt.hashpw(password, BCrypt.gensalt()),
          fullName: 'Seed $role',
          role: role,
        ),
      );
  return (db.select(db.users)..where((u) => u.id.equals(id))).getSingle();
}
