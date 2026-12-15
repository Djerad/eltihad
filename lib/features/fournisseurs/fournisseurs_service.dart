import 'package:drift/drift.dart';

import '../../database/app_database.dart';

/// A supplier with its running ledger balance: positive means the
/// cooperative still owes this supplier (goods bought on credit, not yet
/// paid). Same `debit - credit` principle as [ClientBalance] in
/// `clients_service.dart`, just the accounts-payable mirror of it — debit
/// is a credit purchase (we now owe more), credit is a payment we made
/// (we owe less).
class FournisseurBalance {
  const FournisseurBalance({required this.fournisseur, required this.balance});

  final Fournisseur fournisseur;
  final int balance;
}

/// CRUD for suppliers. Create/edit/delete are restricted to ADMIN/GERANT
/// (see CLAUDE.md roles); checked here, not only hidden in the UI.
/// Recording a payment is restricted the same way — it's a financial
/// settlement, not plain data entry.
class FournisseursService {
  FournisseursService(this._db);

  final AppDatabase _db;

  Stream<List<Fournisseur>> watchAll() {
    final query = _db.select(_db.fournisseurs)..orderBy([(f) => OrderingTerm.asc(f.nom)]);
    return query.watch();
  }

  /// Balance is never stored: it's summed from `tiers_movements` every
  /// time (same principle as stock, rule 1), reacting to changes on either
  /// table (new supplier, new movement from a Bon d'entrée or a payment).
  Stream<List<FournisseurBalance>> watchBalances() {
    final debitSum = _db.tiersMovements.debit.sum();
    final creditSum = _db.tiersMovements.credit.sum();
    final query = _db.select(_db.fournisseurs).join([
      leftOuterJoin(
        _db.tiersMovements,
        _db.tiersMovements.tiersId.equalsExp(_db.fournisseurs.id) &
            _db.tiersMovements.tiersType.equals('FOURNISSEUR'),
      ),
    ])
      ..addColumns([debitSum, creditSum])
      ..groupBy([_db.fournisseurs.id])
      ..orderBy([OrderingTerm.asc(_db.fournisseurs.nom)]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              FournisseurBalance(
                fournisseur: row.readTable(_db.fournisseurs),
                balance: (row.read(debitSum) ?? 0) - (row.read(creditSum) ?? 0),
              ),
          ],
        );
  }

  Stream<List<TiersMovement>> watchMovements(int fournisseurId) {
    final query = _db.select(_db.tiersMovements)
      ..where((t) => t.tiersType.equals('FOURNISSEUR') & t.tiersId.equals(fournisseurId))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return query.watch();
  }

  /// Records a payment made to the supplier: credits the ledger (reduces
  /// what's owed), and — if paid in cash — posts the matching
  /// `cash_movements` OUT (money leaving the till), mirroring
  /// `ClientsService.recordPayment` but in the opposite cash direction.
  /// Capped at the current balance — a payment can never overshoot into a
  /// negative balance (checked here too, not only in the dialog's
  /// validator, since the balance can change between opening the dialog
  /// and submitting it).
  Future<void> recordPayment({
    required User actingUser,
    required int fournisseurId,
    required int montant,
    required String paymentMode,
    String? libelle,
  }) async {
    _requireManager(actingUser);
    if (montant <= 0) {
      throw StateError('Le montant doit être positif.');
    }
    final balance = await _currentBalance(fournisseurId);
    if (montant > balance) {
      throw StateError('Le montant ne peut pas dépasser le solde actuel.');
    }
    final effectiveLibelle = _blankToNull(libelle) ?? 'Paiement fournisseur';
    await _db.transaction(() async {
      final movementId = await _db.into(_db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'FOURNISSEUR',
              tiersId: fournisseurId,
              date: DateTime.now(),
              credit: Value(montant),
              sourceType: const Value('PAIEMENT_FOURNISSEUR'),
              libelle: Value(effectiveLibelle),
            ),
          );
      if (paymentMode == 'Espèces') {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: DateTime.now(),
                type: 'OUT',
                montant: montant,
                sourceType: const Value('PAIEMENT_FOURNISSEUR'),
                sourceId: Value(movementId),
                libelle: Value(effectiveLibelle),
                userId: actingUser.id,
              ),
            );
      }
      await _db.into(_db.auditLog).insert(
            AuditLogCompanion.insert(
              userId: Value(actingUser.id),
              action: 'PAYMENT',
              entity: const Value('tiers_movements'),
              entityId: Value(movementId),
            ),
          );
    });
  }

  /// One-shot version of `watchBalances`'s sum, for validating a single
  /// payment against the balance at submit time.
  Future<int> _currentBalance(int fournisseurId) async {
    final debitSum = _db.tiersMovements.debit.sum();
    final creditSum = _db.tiersMovements.credit.sum();
    final query = _db.selectOnly(_db.tiersMovements)
      ..addColumns([debitSum, creditSum])
      ..where(_db.tiersMovements.tiersType.equals('FOURNISSEUR') & _db.tiersMovements.tiersId.equals(fournisseurId));
    final row = await query.getSingle();
    return (row.read(debitSum) ?? 0) - (row.read(creditSum) ?? 0);
  }

  Future<void> create({
    required User actingUser,
    required String nom,
    String? adresse,
    String? nif,
    String? nis,
    String? article,
    String? rc,
    String? telephone,
  }) async {
    _requireManager(actingUser);
    try {
      await _db.into(_db.fournisseurs).insert(
            FournisseursCompanion.insert(
              nom: nom.trim(),
              adresse: Value(_blankToNull(adresse)),
              nif: Value(_blankToNull(nif)),
              nis: Value(_blankToNull(nis)),
              article: Value(_blankToNull(article)),
              rc: Value(_blankToNull(rc)),
              telephone: Value(_blankToNull(telephone)),
            ),
          );
    } catch (e) {
      throw StateError(_friendlyError(e));
    }
  }

  Future<void> update({required User actingUser, required Fournisseur fournisseur}) async {
    _requireManager(actingUser);
    try {
      await _db.update(_db.fournisseurs).replace(fournisseur);
    } catch (e) {
      throw StateError(_friendlyError(e));
    }
  }

  Future<void> delete({required User actingUser, required int id}) async {
    _requireManager(actingUser);
    try {
      await _db.transaction(() async {
        await (_db.delete(_db.fournisseurs)..where((f) => f.id.equals(id))).go();
        await _db.into(_db.auditLog).insert(
              AuditLogCompanion.insert(
                userId: Value(actingUser.id),
                action: 'DELETE',
                entity: const Value('fournisseurs'),
                entityId: Value(id),
              ),
            );
      });
    } catch (e) {
      throw StateError(_friendlyError(e));
    }
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  String? _blankToNull(String? value) => (value == null || value.trim().isEmpty) ? null : value.trim();

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('FOREIGN KEY constraint failed')) {
      return 'Impossible de supprimer : des données y sont liées.';
    }
    return 'Une erreur est survenue.';
  }
}
