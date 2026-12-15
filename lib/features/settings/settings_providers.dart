import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'settings_service.dart';

final settingsServiceProvider =
    Provider<SettingsService>((ref) => SettingsService(ref.watch(databaseProvider)));

final settingsMapProvider =
    StreamProvider<Map<String, String>>((ref) => ref.watch(settingsServiceProvider).watchSettings());

final taxBracketsProvider =
    StreamProvider<List<TaxBracket>>((ref) => ref.watch(settingsServiceProvider).watchTaxBrackets());

final usersProvider = StreamProvider<List<User>>((ref) => ref.watch(settingsServiceProvider).watchUsers());

final produitUnitesListProvider =
    StreamProvider<List<ProduitUnite>>((ref) => ref.watch(settingsServiceProvider).watchUnites());
