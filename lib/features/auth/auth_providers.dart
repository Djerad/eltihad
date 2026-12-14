import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.watch(databaseProvider)));

/// The logged-in user, or null while on the login screen. Set on successful
/// login, cleared on logout (see [AppShell] and [LoginScreen]).
final currentUserProvider = StateProvider<User?>((ref) => null);
