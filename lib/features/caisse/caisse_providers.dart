import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'caisse_service.dart';

final caisseServiceProvider = Provider<CaisseService>((ref) => CaisseService(ref.watch(databaseProvider)));

final cashMovementsListProvider =
    StreamProvider<List<CashMovement>>((ref) => ref.watch(caisseServiceProvider).watchMovements());

final cashBalanceProvider = StreamProvider<int>((ref) => ref.watch(caisseServiceProvider).watchBalance());
