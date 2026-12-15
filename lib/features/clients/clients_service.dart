import 'package:drift/drift.dart';

import '../../database/app_database.dart';

/// A client with its running ledger balance (CLAUDE.md Phase 5
/// "customer debts"): positive means they owe the coop.
class ClientBalance {
  const ClientBalance({required this.client, required this.balance});

  final Client client;
  final int balance;
}

/// CRUD for clients. Create/edit/delete are restricted to ADMIN/GERANT
/// (see CLAUDE.md roles); checked here, not only hidden in the UI.
/// Recording a payment is restricted the same way — it's a financial
/// settlement, not the plain "sales" data entry CAISSIER is scoped to.
class ClientsService {
  ClientsService(this._db);

  final AppDatabase _db;

  Stream<List<Client>> watchAll() {
    final query = _db.select(_db.clients)..orderBy([(c) => OrderingTerm.asc(c.nom)]);
    return query.watch();
  }

  /// Balance is never stored: it's summed from `tiers_movements` every
  /// time (same principle as stock, rule 1). Reacts to changes on either
  /// table (new client, new movement from a sale/avoir/payment).
  Stream<List<ClientBalance>> watchBalances() {
    final debitSum = _db.tiersMovements.debit.sum();
    final creditSum = _db.tiersMovements.credit.sum();
    final query = _db.select(_db.clients).join([
      leftOuterJoin(
        _db.tiersMovements,
        _db.tiersMovements.tiersId.equalsExp(_db.clients.id) & _db.tiersMovements.tiersType.equals('CLIENT'),
      ),
    ])
      ..addColumns([debitSum, creditSum])
      ..groupBy([_db.clients.id])
      ..orderBy([OrderingTerm.asc(_db.clients.nom)]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              ClientBalance(
                client: row.readTable(_db.clients),
                balance: (row.read(debitSum) ?? 0) - (row.read(creditSum) ?? 0),
              ),
          ],
        );
  }

  Stream<List<TiersMovement>> watchMovements(int clientId) {
    final query = _db.select(_db.tiersMovements)
      ..where((t) => t.tiersType.equals('CLIENT') & t.tiersId.equals(clientId))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return query.watch();
  }

  /// Records a payment against the client's balance: credits the ledger,
  /// and — if paid in cash — posts the matching `cash_movements` IN.
  /// Capped at the current balance — a payment can never overshoot into a
  /// negative balance (checked here too, not only in the dialog's
  /// validator, since the balance can change between opening the dialog
  /// and submitting it).
  Future<void> recordPayment({
    required User actingUser,
    required int clientId,
    required int montant,
    required String paymentMode,
    String? libelle,
  }) async {
    _requireManager(actingUser);
    if (montant <= 0) {
      throw StateError('Le montant doit être positif.');
    }
    final balance = await _currentBalance(clientId);
    if (montant > balance) {
      throw StateError('Le montant ne peut pas dépasser le solde actuel.');
    }
    final effectiveLibelle = _blankToNull(libelle) ?? 'Paiement client';
    await _db.transaction(() async {
      final movementId = await _db.into(_db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'CLIENT',
              tiersId: clientId,
              date: DateTime.now(),
              credit: Value(montant),
              sourceType: const Value('PAIEMENT_CLIENT'),
              libelle: Value(effectiveLibelle),
            ),
          );
      if (paymentMode == 'Espèces') {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: DateTime.now(),
                type: 'IN',
                montant: montant,
                sourceType: const Value('PAIEMENT_CLIENT'),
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
  Future<int> _currentBalance(int clientId) async {
    final debitSum = _db.tiersMovements.debit.sum();
    final creditSum = _db.tiersMovements.credit.sum();
    final query = _db.selectOnly(_db.tiersMovements)
      ..addColumns([debitSum, creditSum])
      ..where(_db.tiersMovements.tiersType.equals('CLIENT') & _db.tiersMovements.tiersId.equals(clientId));
    final row = await query.getSingle();
    return (row.read(debitSum) ?? 0) - (row.read(creditSum) ?? 0);
  }

  Future<void> create({
    required User actingUser,
    required String code,
    required String nom,
    String? adresse,
    String? carteFellah,
    String? nif,
    String? nis,
    String? article,
    String? activite,
    String? telephone,
    int? isEleveurId,
  }) async {
    _requireManager(actingUser);
    try {
      await _db.into(_db.clients).insert(
            ClientsCompanion.insert(
              code: code.trim(),
              nom: nom.trim(),
              adresse: Value(_blankToNull(adresse)),
              carteFellah: Value(_blankToNull(carteFellah)),
              nif: Value(_blankToNull(nif)),
              nis: Value(_blankToNull(nis)),
              article: Value(_blankToNull(article)),
              activite: Value(_blankToNull(activite)),
              telephone: Value(_blankToNull(telephone)),
              isEleveurId: Value(isEleveurId),
            ),
          );
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Ce code existe déjà.'));
    }
  }

  Future<void> update({required User actingUser, required Client client}) async {
    _requireManager(actingUser);
    try {
      await _db.update(_db.clients).replace(client);
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: 'Ce code existe déjà.'));
    }
  }

  Future<void> delete({required User actingUser, required int id}) async {
    _requireManager(actingUser);
    try {
      await _db.transaction(() async {
        await (_db.delete(_db.clients)..where((c) => c.id.equals(id))).go();
        await _db.into(_db.auditLog).insert(
              AuditLogCompanion.insert(
                userId: Value(actingUser.id),
                action: 'DELETE',
                entity: const Value('clients'),
                entityId: Value(id),
              ),
            );
      });
    } catch (e) {
      throw StateError(_friendlyError(e, duplicateMessage: ''));
    }
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  String? _blankToNull(String? value) => (value == null || value.trim().isEmpty) ? null : value.trim();

  String _friendlyError(Object e, {required String duplicateMessage}) {
    final msg = e.toString();
    if (duplicateMessage.isNotEmpty && msg.contains('UNIQUE constraint failed')) return duplicateMessage;
    if (msg.contains('FOREIGN KEY constraint failed')) {
      return 'Impossible de supprimer : des données y sont liées.';
    }
    return 'Une erreur est survenue.';
  }
}
