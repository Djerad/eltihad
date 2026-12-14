import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'laiteries_service.dart';

final laiteriesServiceProvider =
    Provider<LaiteriesService>((ref) => LaiteriesService(ref.watch(databaseProvider)));

final laiteriesListProvider =
    StreamProvider<List<Laiterie>>((ref) => ref.watch(laiteriesServiceProvider).watchAll());
