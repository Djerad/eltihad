import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'fournisseurs_service.dart';

final fournisseursServiceProvider =
    Provider<FournisseursService>((ref) => FournisseursService(ref.watch(databaseProvider)));

final fournisseursListProvider =
    StreamProvider<List<Fournisseur>>((ref) => ref.watch(fournisseursServiceProvider).watchAll());

final fournisseurBalancesProvider = StreamProvider<List<FournisseurBalance>>(
  (ref) => ref.watch(fournisseursServiceProvider).watchBalances(),
);

final fournisseurMovementsProvider = StreamProvider.family<List<TiersMovement>, int>(
  (ref, fournisseurId) => ref.watch(fournisseursServiceProvider).watchMovements(fournisseurId),
);
