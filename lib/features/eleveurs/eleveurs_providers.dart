import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'eleveurs_service.dart';

final eleveursServiceProvider =
    Provider<EleveursService>((ref) => EleveursService(ref.watch(databaseProvider)));

final eleveursListProvider =
    StreamProvider<List<Eleveur>>((ref) => ref.watch(eleveursServiceProvider).watchAll());
