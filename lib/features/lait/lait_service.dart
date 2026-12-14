import 'package:drift/drift.dart';

import '../../core/calculations/milk.dart';
import '../../database/app_database.dart';

/// One breeder's entry for a single day in the fast daily-entry grid.
class MilkEntryInput {
  const MilkEntryInput({
    required this.eleveurId,
    this.litresMatin,
    this.litresSoir,
    this.densite,
    required this.prixUnitaire,
  });

  final int eleveurId;
  final double? litresMatin;
  final double? litresSoir;
  final double? densite;
  final int prixUnitaire;

  bool get isEmpty => (litresMatin == null || litresMatin == 0) && (litresSoir == null || litresSoir == 0);
}

/// A statement with its breeder's name, for the list screen.
class StatementSummary {
  const StatementSummary({required this.statement, required this.eleveurNom});

  final MilkStatement statement;
  final String eleveurNom;
}

/// Daily milk collection, dairy deliveries, and breeder statements
/// (CLAUDE.md Phase 4). All of it is CAISSIER data-entry scope ("milk" is
/// explicitly listed in CLAUDE.md roles), unlike achats/produits/stock.
class LaitService {
  LaitService(this._db);

  final AppDatabase _db;

  // ---------------------------------------------------------------------
  // Daily entry
  // ---------------------------------------------------------------------

  Stream<List<MilkCollection>> watchCollectionsForDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final query = _db.select(_db.milkCollections)
      ..where((c) => c.date.equals(day));
    return query.watch();
  }

  /// Upserts one row per breeder for [date]: updates the existing row if
  /// one exists, inserts otherwise, and deletes it if both liters fields
  /// were cleared back to empty.
  Future<void> saveDailyEntries({required DateTime date, required List<MilkEntryInput> entries}) async {
    final day = DateTime(date.year, date.month, date.day);
    await _db.transaction(() async {
      for (final entry in entries) {
        final existing = await (_db.select(_db.milkCollections)
              ..where((c) => c.eleveurId.equals(entry.eleveurId) & c.date.equals(day)))
            .getSingleOrNull();

        if (entry.isEmpty) {
          if (existing != null) {
            await (_db.delete(_db.milkCollections)..where((c) => c.id.equals(existing.id))).go();
          }
          continue;
        }

        if (existing == null) {
          await _db.into(_db.milkCollections).insert(
                MilkCollectionsCompanion.insert(
                  eleveurId: entry.eleveurId,
                  date: day,
                  litresMatin: Value(entry.litresMatin),
                  litresSoir: Value(entry.litresSoir),
                  densite: Value(entry.densite),
                  prixUnitaire: entry.prixUnitaire,
                ),
              );
        } else {
          await (_db.update(_db.milkCollections)..where((c) => c.id.equals(existing.id))).write(
                MilkCollectionsCompanion(
                  litresMatin: Value(entry.litresMatin),
                  litresSoir: Value(entry.litresSoir),
                  densite: Value(entry.densite),
                  prixUnitaire: Value(entry.prixUnitaire),
                ),
              );
        }
      }
    });
  }

  // ---------------------------------------------------------------------
  // Deliveries to dairies
  // ---------------------------------------------------------------------

  Stream<List<MilkDelivery>> watchDeliveries() {
    final query = _db.select(_db.milkDeliveries)..orderBy([(d) => OrderingTerm.desc(d.date)]);
    return query.watch();
  }

  Future<void> createDelivery({
    required int laiterieId,
    required DateTime date,
    required double litres,
    required int prixUnitaire,
    String? note,
  }) {
    return _db.into(_db.milkDeliveries).insert(
          MilkDeliveriesCompanion.insert(
            laiterieId: laiterieId,
            date: date,
            litres: litres,
            prixUnitaire: prixUnitaire,
            note: Value(_blankToNull(note)),
          ),
        );
  }

  Future<void> updateDelivery(MilkDelivery delivery) => _db.update(_db.milkDeliveries).replace(delivery);

  Future<void> deleteDelivery({required User actingUser, required int id}) async {
    await _db.transaction(() async {
      await (_db.delete(_db.milkDeliveries)..where((d) => d.id.equals(id))).go();
      await _logAudit(actingUser.id, 'DELETE', 'milk_deliveries', id);
    });
  }

  /// Collected (morning + evening) minus delivered, over [start, end].
  Future<double> watchGap({required DateTime start, required DateTime end}) async {
    final collections = await (_db.select(_db.milkCollections)
          ..where((c) => c.date.isBiggerOrEqualValue(start) & c.date.isSmallerOrEqualValue(end)))
        .get();
    final deliveries = await (_db.select(_db.milkDeliveries)
          ..where((d) => d.date.isBiggerOrEqualValue(start) & d.date.isSmallerOrEqualValue(end)))
        .get();

    final totalCollected = collections.fold<double>(0, (sum, c) => sum + (c.litresMatin ?? 0) + (c.litresSoir ?? 0));
    final totalDelivered = deliveries.fold<double>(0, (sum, d) => sum + d.litres);
    return computeCollectionGap(totalCollected: totalCollected, totalDelivered: totalDelivered);
  }

  // ---------------------------------------------------------------------
  // Statements
  // ---------------------------------------------------------------------

  Stream<List<StatementSummary>> watchStatements() {
    final query = _db.select(_db.milkStatements).join([
      innerJoin(_db.eleveurs, _db.eleveurs.id.equalsExp(_db.milkStatements.eleveurId)),
    ])
      ..orderBy([OrderingTerm.desc(_db.milkStatements.periodEnd)]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              StatementSummary(
                statement: row.readTable(_db.milkStatements),
                eleveurNom: '${row.readTable(_db.eleveurs).nom} ${row.readTable(_db.eleveurs).prenom ?? ''}'.trim(),
              ),
          ],
        );
  }

  /// Computes totals for [eleveurId] over [periodStart, periodEnd] and
  /// saves a new DRAFT statement.
  Future<int> generateStatement({
    required int eleveurId,
    required DateTime periodStart,
    required DateTime periodEnd,
    int primes = 0,
  }) async {
    final totals = await _computeTotals(eleveurId: eleveurId, periodStart: periodStart, periodEnd: periodEnd, primes: primes);
    return _db.into(_db.milkStatements).insert(
          MilkStatementsCompanion.insert(
            eleveurId: eleveurId,
            periodStart: periodStart,
            periodEnd: periodEnd,
            totalLitres: totals.totalLitres,
            montantLait: totals.montantLait,
            primes: Value(primes),
            deductionAliments: Value(totals.outstandingDebit),
            net: totals.net,
          ),
        );
  }

  /// Recomputes `primes` on a DRAFT statement.
  Future<void> updateDraftStatement({required int statementId, required int primes}) async {
    final statement = await (_db.select(_db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
    if (statement.statut != 'DRAFT') {
      throw StateError('Seul un relevé en brouillon peut être modifié.');
    }
    final totals = await _computeTotals(
      eleveurId: statement.eleveurId,
      periodStart: statement.periodStart,
      periodEnd: statement.periodEnd,
      primes: primes,
    );
    await (_db.update(_db.milkStatements)..where((s) => s.id.equals(statementId))).write(
          MilkStatementsCompanion(
            totalLitres: Value(totals.totalLitres),
            montantLait: Value(totals.montantLait),
            primes: Value(primes),
            deductionAliments: Value(totals.outstandingDebit),
            net: Value(totals.net),
          ),
        );
  }

  Future<void> deleteDraftStatement({required User actingUser, required int statementId}) async {
    await _db.transaction(() async {
      final statement = await (_db.select(_db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      if (statement.statut != 'DRAFT') {
        throw StateError('Seul un relevé en brouillon peut être supprimé.');
      }
      await (_db.delete(_db.milkStatements)..where((s) => s.id.equals(statementId))).go();
      await _logAudit(actingUser.id, 'DELETE', 'milk_statements', statementId);
    });
  }

  /// Recomputes the statement one last time, posts the milk credit to the
  /// breeder's ledger (rule 6 — this is what makes the compensation
  /// automatic: the credit nets against whatever feed debt is already on
  /// the same ledger), and locks the statement.
  Future<void> validateStatement({required User actingUser, required int statementId}) async {
    await _db.transaction(() async {
      final statement = await (_db.select(_db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      if (statement.statut != 'DRAFT') {
        throw StateError('Seul un relevé en brouillon peut être validé.');
      }
      final totals = await _computeTotals(
        eleveurId: statement.eleveurId,
        periodStart: statement.periodStart,
        periodEnd: statement.periodEnd,
        primes: statement.primes,
      );
      await (_db.update(_db.milkStatements)..where((s) => s.id.equals(statementId))).write(
            MilkStatementsCompanion(
              totalLitres: Value(totals.totalLitres),
              montantLait: Value(totals.montantLait),
              deductionAliments: Value(totals.outstandingDebit),
              net: Value(totals.net),
              statut: const Value('VALIDATED'),
            ),
          );
      await _db.into(_db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'ELEVEUR',
              tiersId: statement.eleveurId,
              date: statement.periodEnd,
              credit: Value(totals.montantLait + statement.primes),
              sourceType: const Value('MILK_STATEMENT'),
              sourceId: Value(statementId),
              libelle: Value('Relevé lait ${_period(statement.periodStart, statement.periodEnd)}'),
            ),
          );
      await _logAudit(actingUser.id, 'VALIDATE', 'milk_statements', statementId);
    });
  }

  /// Pays out the net amount (if positive) and closes the breeder's
  /// balance back down by that amount.
  Future<void> recordPayment({required User actingUser, required int statementId}) async {
    await _db.transaction(() async {
      final statement = await (_db.select(_db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      if (statement.statut != 'VALIDATED') {
        throw StateError('Seul un relevé validé peut être payé.');
      }

      if (statement.net > 0) {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: DateTime.now(),
                type: 'OUT',
                montant: statement.net,
                sourceType: const Value('MILK_PAYMENT'),
                sourceId: Value(statementId),
                libelle: Value('Paiement lait ${_period(statement.periodStart, statement.periodEnd)}'),
                userId: actingUser.id,
              ),
            );
        await _db.into(_db.tiersMovements).insert(
              TiersMovementsCompanion.insert(
                tiersType: 'ELEVEUR',
                tiersId: statement.eleveurId,
                date: DateTime.now(),
                debit: Value(statement.net),
                sourceType: const Value('MILK_PAYMENT'),
                sourceId: Value(statementId),
                libelle: Value('Paiement lait ${_period(statement.periodStart, statement.periodEnd)}'),
              ),
            );
      }

      await (_db.update(_db.milkStatements)..where((s) => s.id.equals(statementId))).write(
            const MilkStatementsCompanion(statut: Value('PAID')),
          );
      await _logAudit(actingUser.id, 'PAYMENT', 'milk_statements', statementId);
    });
  }

  Future<_Totals> _computeTotals({
    required int eleveurId,
    required DateTime periodStart,
    required DateTime periodEnd,
    required int primes,
  }) async {
    final collections = await (_db.select(_db.milkCollections)
          ..where((c) =>
              c.eleveurId.equals(eleveurId) &
              c.date.isBiggerOrEqualValue(periodStart) &
              c.date.isSmallerOrEqualValue(periodEnd)))
        .get();

    var totalLitres = 0.0;
    var montantLait = 0;
    for (final c in collections) {
      final litres = (c.litresMatin ?? 0) + (c.litresSoir ?? 0);
      totalLitres += litres;
      montantLait += (litres * c.prixUnitaire).round();
    }

    final movements = await (_db.select(_db.tiersMovements)
          ..where((t) =>
              t.tiersType.equals('ELEVEUR') &
              t.tiersId.equals(eleveurId) &
              t.date.isSmallerOrEqualValue(periodEnd)))
        .get();
    final outstandingDebit = movements.fold<int>(0, (sum, m) => sum + m.debit - m.credit);

    final net = computeMilkStatementNet(montantLait: montantLait, primes: primes, outstandingDebit: outstandingDebit);
    return _Totals(totalLitres: totalLitres, montantLait: montantLait, outstandingDebit: outstandingDebit, net: net);
  }

  String _period(DateTime start, DateTime end) =>
      '${start.day.toString().padLeft(2, '0')}/${start.month.toString().padLeft(2, '0')} au '
      '${end.day.toString().padLeft(2, '0')}/${end.month.toString().padLeft(2, '0')}/${end.year}';

  String? _blankToNull(String? value) => (value == null || value.trim().isEmpty) ? null : value.trim();

  Future<void> _logAudit(int userId, String action, String entity, int entityId) {
    return _db.into(_db.auditLog).insert(
          AuditLogCompanion.insert(
            userId: Value(userId),
            action: action,
            entity: Value(entity),
            entityId: Value(entityId),
          ),
        );
  }
}

class _Totals {
  const _Totals({
    required this.totalLitres,
    required this.montantLait,
    required this.outstandingDebit,
    required this.net,
  });

  final double totalLitres;
  final int montantLait;
  final int outstandingDebit;
  final int net;
}
