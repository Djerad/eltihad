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
  }) async {
    await _requireAvailableMilk(date: date, litres: litres);
    await _db.into(_db.milkDeliveries).insert(
          MilkDeliveriesCompanion.insert(
            laiterieId: laiterieId,
            date: date,
            litres: litres,
            prixUnitaire: prixUnitaire,
            note: Value(_blankToNull(note)),
          ),
        );
  }

  Future<void> updateDelivery(MilkDelivery delivery) async {
    await _requireAvailableMilk(date: delivery.date, litres: delivery.litres, excludingDeliveryId: delivery.id);
    await _db.update(_db.milkDeliveries).replace(delivery);
  }

  /// Milk actually collected (via Saisie quotidienne) up to and including
  /// [date], minus what's already been delivered — i.e. how much is still
  /// left to deliver. Shown live in the delivery dialog so staff see the
  /// limit before typing, and re-checked server-side below.
  Future<double> availableMilkOn({required DateTime date, int? excludingDeliveryId}) async {
    final collections =
        await (_db.select(_db.milkCollections)..where((c) => c.date.isSmallerOrEqualValue(date))).get();
    final totalCollected = collections.fold<double>(0, (sum, c) => sum + (c.litresMatin ?? 0) + (c.litresSoir ?? 0));

    final deliveries =
        await (_db.select(_db.milkDeliveries)..where((d) => d.date.isSmallerOrEqualValue(date))).get();
    final totalDelivered = deliveries
        .where((d) => d.id != excludingDeliveryId)
        .fold<double>(0, (sum, d) => sum + d.litres);

    return totalCollected - totalDelivered;
  }

  /// A delivery can never invoice more milk than was actually collected
  /// (via the daily Saisie quotidienne) up to its date — otherwise the
  /// printed facture would be for milk that was never validly recorded.
  /// Checked cumulatively (not just same-day), since a delivery often
  /// covers more than one day's collection.
  Future<void> _requireAvailableMilk({
    required DateTime date,
    required double litres,
    int? excludingDeliveryId,
  }) async {
    final available = await availableMilkOn(date: date, excludingDeliveryId: excludingDeliveryId);
    if (litres > available) {
      throw StateError(
        'Quantité invalide : elle dépasse le lait collecté disponible '
        '(${available.toStringAsFixed(1)} L) selon la saisie quotidienne.',
      );
    }
  }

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
    // A second statement overlapping an existing one for the same breeder
    // would re-credit the same milk value to his ledger a second time at
    // validation (and, through the client compensation, corrupt his
    // linked Client balance too) — the milk value must be paid for
    // exactly once per day collected.
    final overlapping = await (_db.select(_db.milkStatements)
          ..where((s) =>
              s.eleveurId.equals(eleveurId) &
              s.periodStart.isSmallerOrEqualValue(periodEnd) &
              s.periodEnd.isBiggerOrEqualValue(periodStart)))
        .get();
    if (overlapping.isNotEmpty) {
      throw StateError('Un relevé existe déjà pour cette période (ou une période qui la chevauche).');
    }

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

  /// Deletes a statement of any status. A DRAFT has no ledger/cash effects
  /// yet, so deleting it is plain data entry (open to every role, like
  /// the rest of this module). A VALIDATED/PAID one already posted real
  /// money movements — `MILK_STATEMENT`/`MILK_COMPENSATION` ledger
  /// credits, and if it was paid, the cash movement and the `MILK_PAYMENT`
  /// ledger debit — so deleting it fully reverses all of those first
  /// (otherwise they'd be left dangling, corrupting the breeder's and his
  /// linked client's balances) and is restricted to ADMIN/GERANT, same as
  /// Avoir/Retour elsewhere in the app.
  Future<void> deleteStatement({required User actingUser, required int statementId}) async {
    await _db.transaction(() async {
      final statement = await (_db.select(_db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      if (statement.statut != 'DRAFT') {
        _requireManager(actingUser);
      }
      await (_db.delete(_db.tiersMovements)
            ..where((t) =>
                t.sourceId.equals(statementId) &
                t.sourceType.isIn(const ['MILK_STATEMENT', 'MILK_COMPENSATION', 'MILK_PAYMENT'])))
          .go();
      await (_db.delete(_db.cashMovements)
            ..where((c) => c.sourceId.equals(statementId) & c.sourceType.equals('MILK_PAYMENT')))
          .go();
      await (_db.delete(_db.milkStatements)..where((s) => s.id.equals(statementId))).go();
      await _logAudit(actingUser.id, 'DELETE', 'milk_statements', statementId);
    });
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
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
      // Automatic compensation (rule 6): settle the breeder's feed debt
      // on his linked client account by crediting it for the portion the
      // milk actually covers — if `net` went negative, part of the debt
      // is left uncompensated on purpose, so it still shows as owed in
      // Clients (synchronized with the statement's negative net) instead
      // of silently disappearing. What IS credited here never gets
      // deducted again on a later statement.
      if (totals.linkedClientId != null && totals.clientCompensation > 0) {
        await _db.into(_db.tiersMovements).insert(
              TiersMovementsCompanion.insert(
                tiersType: 'CLIENT',
                tiersId: totals.linkedClientId!,
                date: statement.periodEnd,
                credit: Value(totals.clientCompensation),
                sourceType: const Value('MILK_COMPENSATION'),
                sourceId: Value(statementId),
                libelle: Value('Compensation lait ${_period(statement.periodStart, statement.periodEnd)}'),
              ),
            );
      }
      await _logAudit(actingUser.id, 'VALIDATE', 'milk_statements', statementId);
    });
  }

  /// Pays out the net amount (if positive) and closes the breeder's
  /// balance back down by that amount. A cash-register movement is only
  /// posted for `Espèces` — Chèque/Virement/Crédit don't move money out
  /// of the physical till (same convention as Clients/Fournisseurs'
  /// `recordPayment`), but the breeder's own ledger is closed either way.
  Future<void> recordPayment({
    required User actingUser,
    required int statementId,
    required String paymentMode,
  }) async {
    await _db.transaction(() async {
      final statement = await (_db.select(_db.milkStatements)..where((s) => s.id.equals(statementId))).getSingle();
      if (statement.statut != 'VALIDATED') {
        throw StateError('Seul un relevé validé peut être payé.');
      }

      if (statement.net > 0) {
        final libelle = 'Paiement lait ($paymentMode) ${_period(statement.periodStart, statement.periodEnd)}';
        if (paymentMode == 'Espèces') {
          await _db.into(_db.cashMovements).insert(
                CashMovementsCompanion.insert(
                  date: DateTime.now(),
                  type: 'OUT',
                  montant: statement.net,
                  sourceType: const Value('MILK_PAYMENT'),
                  sourceId: Value(statementId),
                  libelle: Value(libelle),
                  userId: actingUser.id,
                ),
              );
        }
        await _db.into(_db.tiersMovements).insert(
              TiersMovementsCompanion.insert(
                tiersType: 'ELEVEUR',
                tiersId: statement.eleveurId,
                date: DateTime.now(),
                debit: Value(statement.net),
                sourceType: const Value('MILK_PAYMENT'),
                sourceId: Value(statementId),
                libelle: Value(libelle),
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
    final eleveurDebit = movements.fold<int>(0, (sum, m) => sum + m.debit - m.credit);

    // Automatic compensation (CLAUDE.md rule 6): feed bought on credit is
    // recorded against the breeder's auto-linked client account (Ventes
    // posts there, not to the "ELEVEUR" ledger above), so it has to be
    // looked up separately and folded into the same deduction.
    final linkedClient =
        await (_db.select(_db.clients)..where((c) => c.isEleveurId.equals(eleveurId))).getSingleOrNull();
    var clientDebit = 0;
    if (linkedClient != null) {
      final clientMovements = await (_db.select(_db.tiersMovements)
            ..where((t) =>
                t.tiersType.equals('CLIENT') &
                t.tiersId.equals(linkedClient.id) &
                t.date.isSmallerOrEqualValue(periodEnd)))
          .get();
      final balance = clientMovements.fold<int>(0, (sum, m) => sum + m.debit - m.credit);
      clientDebit = balance > 0 ? balance : 0;
    }

    final outstandingDebit = eleveurDebit + clientDebit;
    final net = computeMilkStatementNet(montantLait: montantLait, primes: primes, outstandingDebit: outstandingDebit);

    // Only compensate (credit) the client's debt up to what the milk is
    // actually worth — crediting the full debt regardless would zero it
    // out of the Clients tab even when `net` went negative, leaving that
    // shortfall invisible anywhere in the app. Capping it here means the
    // amount still showing as owed in Clients always matches `-net`.
    final availableForClient = montantLait + primes - eleveurDebit;
    final clientCompensation = clientDebit == 0
        ? 0
        : (availableForClient > clientDebit ? clientDebit : (availableForClient > 0 ? availableForClient : 0));

    return _Totals(
      totalLitres: totalLitres,
      montantLait: montantLait,
      outstandingDebit: outstandingDebit,
      net: net,
      linkedClientId: linkedClient?.id,
      clientCompensation: clientCompensation,
    );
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
    required this.linkedClientId,
    required this.clientCompensation,
  });

  final double totalLitres;
  final int montantLait;
  final int outstandingDebit;
  final int net;

  /// The breeder's auto-linked client account (if any) and the portion of
  /// his feed debt actually covered by this statement's milk value — see
  /// `_computeTotals`'s doc comment on why it's capped, not the full debt.
  final int? linkedClientId;
  final int clientCompensation;
}
