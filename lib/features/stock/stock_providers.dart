import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'stock_service.dart';

final stockServiceProvider = Provider<StockService>((ref) => StockService(ref.watch(databaseProvider)));

final stockStateListProvider =
    StreamProvider<List<StockState>>((ref) => ref.watch(stockServiceProvider).watchStockState());

final stockMovementsProvider = StreamProvider.family<List<StockMovement>, int>(
  (ref, produitId) => ref.watch(stockServiceProvider).watchMovements(produitId),
);
