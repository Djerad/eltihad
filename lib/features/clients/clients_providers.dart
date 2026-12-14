import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'clients_service.dart';

final clientsServiceProvider =
    Provider<ClientsService>((ref) => ClientsService(ref.watch(databaseProvider)));

final clientsListProvider =
    StreamProvider<List<Client>>((ref) => ref.watch(clientsServiceProvider).watchAll());

final clientBalancesProvider =
    StreamProvider<List<ClientBalance>>((ref) => ref.watch(clientsServiceProvider).watchBalances());

final clientMovementsProvider = StreamProvider.family<List<TiersMovement>, int>(
  (ref, clientId) => ref.watch(clientsServiceProvider).watchMovements(clientId),
);
