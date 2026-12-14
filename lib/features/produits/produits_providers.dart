import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'produits_service.dart';

final produitsServiceProvider =
    Provider<ProduitsService>((ref) => ProduitsService(ref.watch(databaseProvider)));

final produitsListProvider =
    StreamProvider<List<Produit>>((ref) => ref.watch(produitsServiceProvider).watchAll());
