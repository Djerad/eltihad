import 'package:bcrypt/bcrypt.dart';
import 'package:drift/drift.dart';

import '../../database/app_database.dart';

/// Thrown on a failed login attempt; the message is shown to the user as-is.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Login/logout. User management (create/edit/deactivate) lives in
/// features/settings, since it is an ADMIN-only settings concern.
class AuthService {
  AuthService(this._db);

  final AppDatabase _db;

  Future<User> login(String username, String password) async {
    final user = await (_db.select(_db.users)..where((u) => u.username.equals(username.trim())))
        .getSingleOrNull();

    if (user == null || !BCrypt.checkpw(password, user.passwordHash)) {
      throw AuthException('Identifiant ou mot de passe incorrect.');
    }
    if (!user.active) {
      throw AuthException('Ce compte est désactivé.');
    }

    await _db.into(_db.auditLog).insert(
          AuditLogCompanion.insert(
            userId: Value(user.id),
            action: 'LOGIN',
            entity: const Value('users'),
            entityId: Value(user.id),
          ),
        );

    return user;
  }
}
