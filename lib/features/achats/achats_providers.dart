import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../database/database_providers.dart';
import 'achats_service.dart';

final achatsServiceProvider = Provider<AchatsService>((ref) => AchatsService(ref.watch(databaseProvider)));

final achatsListProvider =
    StreamProvider<List<AchatSummary>>((ref) => ref.watch(achatsServiceProvider).watchAll());

final achatLinesProvider = StreamProvider.family<List<DocumentLine>, int>(
  (ref, documentId) => ref.watch(achatsServiceProvider).watchLines(documentId),
);

final achatReturnProvider = StreamProvider.family<Document?, int>(
  (ref, bonEntreeId) => ref.watch(achatsServiceProvider).watchReturnFor(bonEntreeId),
);
