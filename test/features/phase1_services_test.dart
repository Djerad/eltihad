// Service-layer tests for Phase 1: login, role enforcement, and CRUD
// error handling. These exercise the business rules directly rather than
// through the UI (the widget test covers the login -> navigate -> logout
// flow once).

import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/auth/auth_service.dart';
import 'package:etahadi/features/eleveurs/eleveurs_service.dart';
import 'package:etahadi/features/settings/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  group('AuthService', () {
    test('logs in with the correct password and writes an audit log entry', () async {
      await SettingsService(db).createUser(
        actingUser: await _seedAdmin(db),
        username: 'alice',
        password: 'secret123',
        fullName: 'Alice',
        role: 'GERANT',
      );

      final user = await AuthService(db).login('alice', 'secret123');
      expect(user.fullName, 'Alice');

      final logs = await db.select(db.auditLog).get();
      expect(logs.where((l) => l.action == 'LOGIN'), isNotEmpty);
    });

    test('rejects a wrong password', () async {
      await SettingsService(db).createUser(
        actingUser: await _seedAdmin(db),
        username: 'bob',
        password: 'secret123',
        fullName: 'Bob',
        role: 'CAISSIER',
      );

      expect(() => AuthService(db).login('bob', 'wrong'), throwsA(isA<AuthException>()));
    });

    test('rejects a deactivated account', () async {
      final admin = await _seedAdmin(db);
      final settings = SettingsService(db);
      await settings.createUser(
        actingUser: admin,
        username: 'carl',
        password: 'secret123',
        fullName: 'Carl',
        role: 'CAISSIER',
      );
      final carl = await (db.select(db.users)..where((u) => u.username.equals('carl'))).getSingle();
      await settings.updateUser(
        actingUser: admin,
        id: carl.id,
        fullName: carl.fullName,
        role: carl.role,
        active: false,
      );

      expect(() => AuthService(db).login('carl', 'secret123'), throwsA(isA<AuthException>()));
    });
  });

  group('EleveursService role enforcement', () {
    test('CAISSIER cannot create a breeder', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final service = EleveursService(db);

      expect(
        () => service.create(actingUser: caissier, code: 'ELV-100', nom: 'Test'),
        throwsA(isA<StateError>()),
      );
    });

    test('GERANT can create, and a duplicate code is rejected with a friendly message', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = EleveursService(db);

      await service.create(actingUser: gerant, code: 'ELV-100', nom: 'Premier');
      expect(
        () => service.create(actingUser: gerant, code: 'ELV-100', nom: 'Doublon'),
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', contains('existe déjà')),
        ),
      );
    });

    test('a breeder can be created with no RIB at all (bank info stays optional)', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = EleveursService(db);

      await service.create(actingUser: gerant, code: 'ELV-200', nom: 'Sans banque');
      final eleveur = await (db.select(db.eleveurs)..where((e) => e.code.equals('ELV-200'))).getSingle();
      expect(eleveur.rib, isNull);
    });

    test('a 20-digit RIB is accepted and leading zeros are preserved', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = EleveursService(db);

      await service.create(actingUser: gerant, code: 'ELV-201', nom: 'Avec RIB', rib: '00123456789012345678');
      final eleveur = await (db.select(db.eleveurs)..where((e) => e.code.equals('ELV-201'))).getSingle();
      expect(eleveur.rib, '00123456789012345678');
    });

    test('the backend rejects a RIB that is not exactly 20 digits, even if the UI is bypassed', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = EleveursService(db);

      expect(
        () => service.create(actingUser: gerant, code: 'ELV-202', nom: 'RIB invalide', rib: '12345'),
        throwsA(isA<StateError>()),
      );
      expect(
        () => service.create(actingUser: gerant, code: 'ELV-203', nom: 'RIB lettres', rib: '1234567890123456789A'),
        throwsA(isA<StateError>()),
      );
    });

    test('creating a breeder also creates a linked client, with the breeder/client fields mirrored', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = EleveursService(db);

      await service.create(
        actingUser: gerant,
        code: 'ELV-300',
        nom: 'Benali',
        prenom: 'Karim',
        telephone: '0661111111',
        adresse: 'Souk Ahras',
      );

      final eleveur = await (db.select(db.eleveurs)..where((e) => e.code.equals('ELV-300'))).getSingle();
      final client = await (db.select(db.clients)..where((c) => c.isEleveurId.equals(eleveur.id))).getSingle();

      expect(client.nom, 'Benali Karim');
      expect(client.telephone, '0661111111');
      expect(client.adresse, 'Souk Ahras');
      expect(client.isEleveurId, eleveur.id);
    });

    test('the auto-created client code keeps incrementing alongside manually created clients', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = EleveursService(db);

      await db.into(db.clients).insert(ClientsCompanion.insert(code: 'CLI-001', nom: 'Existant'));
      await service.create(actingUser: gerant, code: 'ELV-301', nom: 'Deuxième éleveur');

      final eleveur = await (db.select(db.eleveurs)..where((e) => e.code.equals('ELV-301'))).getSingle();
      final client = await (db.select(db.clients)..where((c) => c.isEleveurId.equals(eleveur.id))).getSingle();
      expect(client.code, 'CLI-002');
    });
  });

  group('SettingsService users (ADMIN only)', () {
    test('a GERANT cannot create a user', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      expect(
        () => SettingsService(db).createUser(
          actingUser: gerant,
          username: 'x',
          password: 'secret123',
          fullName: 'X',
          role: 'CAISSIER',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('an admin cannot delete their own account', () async {
      final admin = await _seedAdmin(db);
      expect(
        () => SettingsService(db).deleteUser(actingUser: admin, id: admin.id),
        throwsA(isA<StateError>()),
      );
    });
  });
}

/// Inserts a first ADMIN directly (bypassing the service, which would
/// otherwise need an existing admin to call it — exactly the bootstrap
/// problem `seedDemoData` solves in the real app).
Future<User> _seedAdmin(AppDatabase db) => _seedUser(db, role: 'ADMIN');

Future<User> _seedUser(AppDatabase db, {required String role}) async {
  final id = await db.into(db.users).insert(
        UsersCompanion.insert(
          username: 'seed_${role.toLowerCase()}_${DateTime.now().microsecondsSinceEpoch}',
          passwordHash: 'unused',
          fullName: 'Seed $role',
          role: role,
        ),
      );
  return (db.select(db.users)..where((u) => u.id.equals(id))).getSingle();
}
