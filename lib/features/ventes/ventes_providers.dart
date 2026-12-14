import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'ventes_service.dart';

final ventesServiceProvider = Provider<VentesService>((ref) => VentesService(ref.watch(databaseProvider)));

final ventesListProvider =
    StreamProvider<List<VenteSummary>>((ref) => ref.watch(ventesServiceProvider).watchAll());

final venteLinesProvider = StreamProvider.family<List<DocumentLine>, int>(
  (ref, documentId) => ref.watch(ventesServiceProvider).watchLines(documentId),
);

final venteAvoirProvider = StreamProvider.family<Document?, int>(
  (ref, factureId) => ref.watch(ventesServiceProvider).watchAvoirFor(factureId),
);
