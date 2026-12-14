import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../database/app_database.dart';
import '../../database/settings_keys.dart';

/// Bump this alongside `pubspec.yaml`'s `version:` — there is no
/// `package_info_plus` dependency to read it at runtime, and adding one
/// just for this string isn't worth it (CLAUDE.md: "no packages unless
/// needed").
const _appVersion = '1.0.0';

/// One `.etb` file's manifest, shown to the admin before restoring.
class BackupManifestPreview {
  const BackupManifestPreview({
    required this.date,
    required this.appVersion,
    required this.schemaVersion,
    required this.user,
    required this.type,
    required this.recordCounts,
  });

  final DateTime date;
  final String appVersion;
  final int schemaVersion;
  final String user;
  final String type;
  final Map<String, int> recordCounts;
}

/// One backup file for the history screen. Deliberately *not* stored in
/// the database being backed up — the catalog is derived by scanning the
/// backup folder and reading each file's own manifest, so it survives
/// even if the live database is lost (CLAUDE.md "Backup history screen").
class BackupInfo {
  const BackupInfo({
    required this.path,
    required this.date,
    required this.sizeBytes,
    required this.type,
    required this.status,
  });

  final String path;
  final DateTime date;
  final int sizeBytes;

  /// AUTO / MANUEL / SECURITE (the safety backup taken before a restore).
  final String type;

  /// OK / CORROMPU.
  final String status;
}

/// Full backup & restore (CLAUDE.md "Backup & Restore"): one `.etb` file
/// (ZIP: `database.sqlite` + `files/` + `manifest.json`), manual and
/// best-effort automatic backups, restore with a mandatory safety backup
/// first, and an all-tables Excel export. ADMIN and GERANT can create
/// backups; only ADMIN can restore.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  /// Returns the created file, or null if the user cancelled the folder
  /// picker.
  Future<File?> backupNow({required User actingUser}) async {
    final folderUri = await FilePicker.pickDirectory(dialogTitle: 'Choisir le dossier de sauvegarde');
    if (folderUri == null) return null;
    return createBackupAt(folder: folderUri.toFilePath(), actingUser: actingUser, type: 'MANUEL');
  }

  /// The actual backup logic, kept separate from [backupNow]'s folder
  /// picker so it's directly unit-testable (and reusable — this is also
  /// what [runAutoBackupIfDue] and [restore]'s safety backup call, both
  /// with `actingUser: null` since there's no logged-in user to check).
  Future<File> createBackupAt({required String folder, User? actingUser, required String type}) {
    if (actingUser != null) {
      _requireManager(actingUser);
    }
    return _createBackupFile(folder: folder, actingUser: actingUser, type: type);
  }

  /// Called once at app start (and ideally once more at app close — see
  /// [main.dart]). Never throws: a failed automatic backup must not block
  /// the app. Also best-effort mirrors to any detected removable drive.
  Future<void> runAutoBackupIfDue() async {
    try {
      final settings = await _settingsMap();
      if (settings[SettingsKeys.backupAutoEnabled] != 'true') return;
      final folder = settings[SettingsKeys.backupFolder];
      if (folder == null || folder.isEmpty || !Directory(folder).existsSync()) return;

      final today = DateTime.now();
      final lastRun = DateTime.tryParse(settings[SettingsKeys.backupLastAutoDate] ?? '');
      if (lastRun != null && _isSameDay(lastRun, today)) return;

      await _createBackupFile(folder: folder, actingUser: null, type: 'AUTO');
      for (final drive in detectRemovableDrives()) {
        try {
          await _createBackupFile(folder: drive, actingUser: null, type: 'AUTO');
        } catch (_) {
          // A removable drive copy failing is not fatal to the main backup.
        }
      }
      await _db.into(_db.settings).insertOnConflictUpdate(
            SettingsCompanion.insert(key: SettingsKeys.backupLastAutoDate, value: Value(today.toIso8601String())),
          );
    } catch (_) {
      // Swallow: automatic backup must never crash app start/close.
    }
  }

  /// Best-effort: `dart:io` has no native "is this a USB drive" check.
  /// On Windows this just treats any drive letter beyond the system one
  /// as a candidate — good enough for a small office where the only
  /// secondary drive is typically a USB stick. A false positive (a second
  /// internal disk) just means one harmless extra copy.
  List<String> detectRemovableDrives() {
    if (!Platform.isWindows) return const [];
    final drives = <String>[];
    for (final letter in 'DEFGHIJKLMNOPQRSTUVWXYZ'.split('')) {
      final root = '$letter:\\';
      if (Directory(root).existsSync()) {
        drives.add(root);
      }
    }
    return drives;
  }

  /// Scans [folder] for `*.etb` files and reads each one's manifest.
  Future<List<BackupInfo>> listBackups(String folder) async {
    final dir = Directory(folder);
    if (!dir.existsSync()) return const [];

    final infos = <BackupInfo>[];
    for (final entity in dir.listSync()) {
      if (entity is! File || !entity.path.endsWith('.etb')) continue;
      final stat = entity.statSync();
      try {
        final manifest = await readManifest(entity.path);
        infos.add(BackupInfo(
          path: entity.path,
          date: manifest.date,
          sizeBytes: stat.size,
          type: manifest.type,
          status: 'OK',
        ));
      } catch (_) {
        infos.add(BackupInfo(
          path: entity.path,
          date: stat.modified,
          sizeBytes: stat.size,
          type: '-',
          status: 'CORROMPU',
        ));
      }
    }
    infos.sort((a, b) => b.date.compareTo(a.date));
    return infos;
  }

  Future<BackupManifestPreview> readManifest(String etbPath) async {
    final archive = ZipDecoder().decodeBytes(await File(etbPath).readAsBytes());
    final manifestFile = archive.findFile('manifest.json');
    if (manifestFile == null) {
      throw StateError('Fichier de sauvegarde invalide : manifest introuvable.');
    }
    final manifest = jsonDecode(utf8.decode(manifestFile.content as List<int>)) as Map<String, dynamic>;
    return BackupManifestPreview(
      date: DateTime.parse(manifest['date'] as String),
      appVersion: manifest['appVersion'] as String,
      schemaVersion: manifest['schemaVersion'] as int,
      user: manifest['user'] as String,
      type: manifest['type'] as String,
      recordCounts: Map<String, int>.from(manifest['recordCounts'] as Map),
    );
  }

  /// Verifies the admin password, takes a safety backup of the *current*
  /// data, validates the target backup's checksum and schema version,
  /// then replaces the live database file and restarts the app.
  ///
  /// [restartApp] defaults to the real process-restart but is injectable
  /// so tests can verify everything up to that point without actually
  /// relaunching. [targetDbFile] likewise defaults to the real app
  /// database file but is injectable so tests (which run against an
  /// in-memory database with no real file on disk) can point it at a
  /// temp file instead.
  Future<void> restore({
    required User actingUser,
    required String etbPath,
    required String adminPassword,
    Future<void> Function()? restartApp,
    File? targetDbFile,
  }) async {
    _requireAdmin(actingUser);
    if (!BCrypt.checkpw(adminPassword, actingUser.passwordHash)) {
      throw StateError('Mot de passe administrateur incorrect.');
    }

    final bytes = await File(etbPath).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final manifestFile = archive.findFile('manifest.json');
    if (manifestFile == null) {
      throw StateError('Fichier de sauvegarde invalide : manifest introuvable.');
    }
    final manifest = jsonDecode(utf8.decode(manifestFile.content as List<int>)) as Map<String, dynamic>;
    final schemaVersion = manifest['schemaVersion'] as int;
    if (schemaVersion > _db.schemaVersion) {
      throw StateError('Cette sauvegarde provient d\'une version plus récente de l\'application.');
    }

    final dbFile = archive.findFile('database.sqlite');
    if (dbFile == null) {
      throw StateError('Fichier de sauvegarde invalide : base de données introuvable.');
    }
    final dbBytes = Uint8List.fromList(dbFile.content as List<int>);
    final checksum = sha256.convert(dbBytes).toString();
    if (checksum != manifest['checksum']) {
      throw StateError('Somme de contrôle invalide : le fichier de sauvegarde est corrompu.');
    }

    final currentDbFile = targetDbFile ?? await resolveDatabaseFile();
    await currentDbFile.parent.create(recursive: true);
    // Safety backup first — always, and never skipped on failure.
    await _createBackupFile(folder: currentDbFile.parent.path, actingUser: actingUser, type: 'SECURITE');

    await _db.into(_db.auditLog).insert(
          AuditLogCompanion.insert(
            userId: Value(actingUser.id),
            action: 'RESTORE',
            entity: const Value('database'),
            details: Value(etbPath),
          ),
        );

    await _db.close();
    await currentDbFile.writeAsBytes(dbBytes, flush: true);

    final filesDir = Directory(p.join(currentDbFile.parent.path, 'files'));
    for (final file in archive.files) {
      if (!file.isFile || !file.name.startsWith('files/')) continue;
      final outFile = File(p.join(filesDir.path, p.basename(file.name)));
      await outFile.parent.create(recursive: true);
      await outFile.writeAsBytes(file.content as List<int>, flush: true);
    }

    await (restartApp ?? _restartApp)();
  }

  Future<void> _restartApp() async {
    await Process.start(Platform.resolvedExecutable, Platform.executableArguments, mode: ProcessStartMode.detached);
    exit(0);
  }

  /// One sheet per table, in one workbook, for the client's archives
  /// (CLAUDE.md: "except password hashes").
  Future<Uint8List> exportAllDataToExcel({required User actingUser}) async {
    _requireManager(actingUser);
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    var isFirstSheet = true;

    for (final table in _db.allTables) {
      final tableName = table.actualTableName;
      final columns = table.$columns;
      final passwordHashIndex = tableName == 'users' ? columns.indexWhere((c) => c.name == 'password_hash') : -1;

      final sheetName = tableName.length > 31 ? tableName.substring(0, 31) : tableName;
      if (isFirstSheet && defaultSheet != null) {
        excel.rename(defaultSheet, sheetName);
        isFirstSheet = false;
      }

      excel.appendRow(sheetName, [
        for (var i = 0; i < columns.length; i++)
          if (i != passwordHashIndex) TextCellValue(columns[i].name),
      ]);

      final result = await _db.customSelect('SELECT * FROM "$tableName"').get();
      for (final row in result) {
        excel.appendRow(sheetName, [
          for (var i = 0; i < columns.length; i++)
            if (i != passwordHashIndex) TextCellValue(_cellToString(row, columns[i])),
        ]);
      }
    }

    final bytes = excel.encode();
    if (bytes == null) {
      throw StateError('Erreur lors de la génération du fichier Excel.');
    }
    return Uint8List.fromList(bytes);
  }

  /// Reads [column] from [row] under its real Dart type (via drift's own
  /// type mapping, not a hand-rolled guess at SQLite's storage format) and
  /// renders it as a plain string for the export.
  String _cellToString(QueryRow row, GeneratedColumn column) {
    if (row.data[column.name] == null) return '';
    if (column.type == DriftSqlType.dateTime) {
      return row.read<DateTime>(column.name).toIso8601String();
    }
    if (column.type == DriftSqlType.bool) {
      return row.read<bool>(column.name) ? 'Oui' : 'Non';
    }
    if (column.type == DriftSqlType.double) {
      return row.read<double>(column.name).toString();
    }
    if (column.type == DriftSqlType.int || column.type == DriftSqlType.bigInt) {
      return row.read<int>(column.name).toString();
    }
    return row.read<String>(column.name);
  }

  Future<void> _addLogoToArchive(Archive archive) async {
    final logoPath = (await (_db.select(_db.settings)..where((s) => s.key.equals(SettingsKeys.logoPath)))
            .getSingleOrNull())
        ?.value;
    if (logoPath == null || logoPath.isEmpty) return;
    final logoFile = File(logoPath);
    if (!logoFile.existsSync()) return;
    final bytes = await logoFile.readAsBytes();
    archive.addFile(ArchiveFile('files/${p.basename(logoPath)}', bytes.length, bytes));
  }

  Future<File> _createBackupFile({required String folder, User? actingUser, required String type}) async {
    await Directory(folder).create(recursive: true);

    final tempDir = await Directory.systemTemp.createTemp('ettahadi_backup_');
    try {
      final tempSqlite = File(p.join(tempDir.path, 'database.sqlite'));
      final escapedPath = tempSqlite.path.replaceAll("'", "''");
      await _db.customStatement("VACUUM INTO '$escapedPath'");
      final dbBytes = await tempSqlite.readAsBytes();
      final checksum = sha256.convert(dbBytes).toString();
      final counts = await _recordCounts();

      final manifest = {
        'appVersion': _appVersion,
        'schemaVersion': _db.schemaVersion,
        'date': DateTime.now().toIso8601String(),
        'user': actingUser?.username ?? 'system',
        'type': type,
        'recordCounts': counts,
        'checksum': checksum,
      };

      final archive = Archive()
        ..addFile(ArchiveFile('database.sqlite', dbBytes.length, dbBytes))
        ..addFile(ArchiveFile.string('manifest.json', jsonEncode(manifest)));
      await _addLogoToArchive(archive);

      final zipBytes = ZipEncoder().encode(archive);
      if (zipBytes == null) {
        throw StateError('Erreur lors de la création du fichier de sauvegarde.');
      }

      final timestamp = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
      final outFile = File(p.join(folder, 'ettahadi_backup_$timestamp.etb'));
      await outFile.writeAsBytes(zipBytes, flush: true);

      if (actingUser != null) {
        await _db.into(_db.auditLog).insert(
              AuditLogCompanion.insert(
                userId: Value(actingUser.id),
                action: 'BACKUP',
                entity: const Value('database'),
                details: Value(outFile.path),
              ),
            );
      }

      await _pruneOldBackups(folder);
      return outFile;
    } finally {
      await tempDir.delete(recursive: true);
    }
  }

  Future<void> _pruneOldBackups(String folder) async {
    final keepCountStr = (await (_db.select(_db.settings)..where((s) => s.key.equals(SettingsKeys.backupKeepCount)))
            .getSingleOrNull())
        ?.value;
    final keepCount = int.tryParse(keepCountStr ?? '') ?? 30;

    final files = Directory(folder).listSync().whereType<File>().where((f) => f.path.endsWith('.etb')).toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    for (final file in files.skip(keepCount)) {
      try {
        await file.delete();
      } catch (_) {
        // Not fatal — a locked/read-only file just stays until next prune.
      }
    }
  }

  Future<Map<String, int>> _recordCounts() async {
    final counts = <String, int>{};
    for (final table in _db.allTables) {
      final row = await _db.customSelect('SELECT COUNT(*) AS c FROM "${table.actualTableName}"').getSingle();
      counts[table.actualTableName] = row.read<int>('c');
    }
    return counts;
  }

  Future<Map<String, String>> _settingsMap() async {
    final rows = await _db.select(_db.settings).get();
    return {for (final row in rows) row.key: row.value ?? ''};
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  void _requireAdmin(User actingUser) {
    if (actingUser.role != 'ADMIN') {
      throw StateError("Seul l'administrateur peut restaurer une sauvegarde.");
    }
  }
}
