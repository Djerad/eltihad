import 'package:drift/drift.dart';

import 'eleveurs.dart';
import 'laiteries.dart';

/// One row per breeder per day: morning/evening liters collected.
/// `prixUnitaire` (centimes) is the base/subsidized price applied that day.
class MilkCollections extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get eleveurId => integer().references(Eleveurs, #id)();

  DateTimeColumn get date => dateTime()();

  RealColumn get litresMatin => real().nullable()();

  RealColumn get litresSoir => real().nullable()();

  RealColumn get densite => real().nullable()();

  IntColumn get prixUnitaire => integer()();
}

/// Milk delivered by the cooperative to a dairy, used to compute the gap
/// between collected and delivered volumes.
class MilkDeliveries extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get laiterieId => integer().references(Laiteries, #id)();

  DateTimeColumn get date => dateTime()();

  RealColumn get litres => real()();

  IntColumn get prixUnitaire => integer()();

  TextColumn get note => text().nullable()();
}

/// Monthly/half-month settlement per breeder: milk value + bonuses - feed
/// credit (compensation) = net amount to pay.
class MilkStatements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get eleveurId => integer().references(Eleveurs, #id)();

  DateTimeColumn get periodStart => dateTime()();

  DateTimeColumn get periodEnd => dateTime()();

  RealColumn get totalLitres => real()();

  IntColumn get montantLait => integer()();

  IntColumn get primes => integer().withDefault(const Constant(0))();

  IntColumn get deductionAliments =>
      integer().withDefault(const Constant(0))();

  IntColumn get net => integer()();

  /// DRAFT / VALIDATED / PAID
  TextColumn get statut => text().withDefault(const Constant('DRAFT'))();
}
