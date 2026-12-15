import 'package:drift/drift.dart';

import '../../core/calculations/document_totals.dart';
import '../../core/calculations/stock_calculations.dart';
import '../../database/app_database.dart';

const _docType = 'BON_ENTREE';

/// Return/cancellation of a validated Bon d'entrée — the achats mirror of
/// `ventesService`'s `AVOIR`: its own numbering sequence, linked back via
/// `avoirOfId`, reversing the stock and ledger/cash effect of the original.
const _returnDocType = 'RETOUR_ACHAT';

/// Valid values for a Bon d'entrée's `documents.payment_mode`. Named
/// distinctly from `ventes_service.paymentModes` since `rapports_service`
/// imports both (same list of values, but a separate top-level constant
/// avoids a name collision).
const achatPaymentModes = ['Espèces', 'Chèque', 'Virement', 'Crédit'];

/// One line to create/replace on a draft Bon d'entrée. `designation` is
/// captured from the product at save time so later edits to the product
/// never change an already-saved line (CLAUDE.md rule 4).
class AchatLineInput {
  const AchatLineInput({
    required this.produitId,
    required this.designation,
    required this.quantite,
    required this.prixUnitaire,
    required this.tvaRate,
  });

  final int produitId;
  final String designation;
  final double quantite;
  final int prixUnitaire;
  final double tvaRate;
}

/// A Bon d'entrée with its supplier name, for the list screen.
class AchatSummary {
  const AchatSummary({required this.document, required this.fournisseurNom});

  final Document document;
  final String fournisseurNom;
}

/// Purchase entries (Bon d'entrée) from suppliers. A draft can be edited or
/// deleted freely; validating assigns the sequential number inside a
/// transaction and creates the IN stock movements (CLAUDE.md rules 1-4, 8).
/// Restricted to ADMIN/GERANT, like the other stock/catalog features.
class AchatsService {
  AchatsService(this._db);

  final AppDatabase _db;

  Stream<List<AchatSummary>> watchAll() {
    final query = _db.select(_db.documents).join([
      innerJoin(_db.fournisseurs, _db.fournisseurs.id.equalsExp(_db.documents.tiersId)),
    ])
      ..where(_db.documents.type.isIn([_docType, _returnDocType]))
      ..orderBy([OrderingTerm.desc(_db.documents.date)]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              AchatSummary(
                document: row.readTable(_db.documents),
                fournisseurNom: row.readTable(_db.fournisseurs).nom,
              ),
          ],
        );
  }

  Stream<List<DocumentLine>> watchLines(int documentId) {
    final query = _db.select(_db.documentLines)
      ..where((l) => l.documentId.equals(documentId))
      ..orderBy([(l) => OrderingTerm.asc(l.id)]);
    return query.watch();
  }

  /// The return (`RETOUR_ACHAT`) cancelling [bonEntreeId], if one exists.
  Stream<Document?> watchReturnFor(int bonEntreeId) {
    final query = _db.select(_db.documents)
      ..where((d) => d.type.equals(_returnDocType) & d.avoirOfId.equals(bonEntreeId));
    return query.watchSingleOrNull();
  }

  Future<int> createDraft({
    required User actingUser,
    required int fournisseurId,
    required DateTime date,
    required String paymentMode,
    required List<AchatLineInput> lines,
  }) async {
    _requireManager(actingUser);
    _requireLines(lines);
    _requirePaymentMode(paymentMode);
    final totals = computeDocumentTotals(_asAmounts(lines));

    return _db.transaction(() async {
      final documentId = await _db.into(_db.documents).insert(
            DocumentsCompanion.insert(
              type: _docType,
              annee: date.year,
              date: date,
              tiersType: 'FOURNISSEUR',
              tiersId: fournisseurId,
              paymentMode: Value(paymentMode),
              totalHt: Value(totals.totalHt),
              totalTva: Value(totals.totalTva),
              totalTtc: Value(totals.totalTtc),
              createdBy: actingUser.id,
            ),
          );
      await _replaceLines(documentId, lines);
      return documentId;
    });
  }

  Future<void> updateDraft({
    required User actingUser,
    required int documentId,
    required int fournisseurId,
    required DateTime date,
    required String paymentMode,
    required List<AchatLineInput> lines,
  }) async {
    _requireManager(actingUser);
    _requireLines(lines);
    _requirePaymentMode(paymentMode);
    final totals = computeDocumentTotals(_asAmounts(lines));

    await _db.transaction(() async {
      final doc = await (_db.select(_db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      if (doc.statut != 'DRAFT') {
        throw StateError('Seul un brouillon peut être modifié.');
      }
      await (_db.update(_db.documents)..where((d) => d.id.equals(documentId))).write(
            DocumentsCompanion(
              date: Value(date),
              annee: Value(date.year),
              tiersId: Value(fournisseurId),
              paymentMode: Value(paymentMode),
              totalHt: Value(totals.totalHt),
              totalTva: Value(totals.totalTva),
              totalTtc: Value(totals.totalTtc),
            ),
          );
      await _replaceLines(documentId, lines);
    });
  }

  Future<void> deleteDraft({required User actingUser, required int documentId}) async {
    _requireManager(actingUser);
    await _db.transaction(() async {
      final doc = await (_db.select(_db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      if (doc.statut != 'DRAFT') {
        throw StateError('Seul un brouillon peut être supprimé.');
      }
      await (_db.delete(_db.documentLines)..where((l) => l.documentId.equals(documentId))).go();
      await (_db.delete(_db.documents)..where((d) => d.id.equals(documentId))).go();
      await _logAudit(actingUser.id, 'DELETE', documentId);
    });
  }

  /// Assigns the sequential number (per type/year, never reused) and
  /// creates one IN stock movement per line.
  Future<void> validate({required User actingUser, required int documentId}) async {
    _requireManager(actingUser);
    await _db.transaction(() async {
      final doc = await (_db.select(_db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      if (doc.statut != 'DRAFT') {
        throw StateError('Seul un brouillon peut être validé.');
      }
      final lines =
          await (_db.select(_db.documentLines)..where((l) => l.documentId.equals(documentId))).get();
      if (lines.isEmpty) {
        throw StateError('Le bon doit contenir au moins une ligne.');
      }

      final existing = await (_db.select(_db.numbering)
            ..where((n) => n.docType.equals(_docType) & n.annee.equals(doc.annee)))
          .getSingleOrNull();
      final nextNumber = (existing?.lastNumber ?? 0) + 1;
      await _db.into(_db.numbering).insertOnConflictUpdate(
            NumberingCompanion.insert(docType: _docType, annee: doc.annee, lastNumber: Value(nextNumber)),
          );

      await (_db.update(_db.documents)..where((d) => d.id.equals(documentId))).write(
            DocumentsCompanion(numero: Value(nextNumber), statut: const Value('VALIDATED')),
          );

      for (final line in lines) {
        await _db.into(_db.stockMovements).insert(
              StockMovementsCompanion.insert(
                produitId: line.produitId,
                type: 'IN',
                quantite: line.quantite,
                date: doc.date,
                documentId: Value(documentId),
              ),
            );
      }

      final libelle = "Achat bon d'entrée n° $nextNumber/${doc.annee}";
      if (doc.paymentMode == 'Crédit') {
        await _db.into(_db.tiersMovements).insert(
              TiersMovementsCompanion.insert(
                tiersType: doc.tiersType,
                tiersId: doc.tiersId,
                date: doc.date,
                debit: Value(doc.totalTtc),
                sourceType: const Value('ACHAT'),
                sourceId: Value(documentId),
                libelle: Value(libelle),
              ),
            );
      } else if (doc.paymentMode == 'Espèces') {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: doc.date,
                type: 'OUT',
                montant: doc.totalTtc,
                sourceType: const Value('ACHAT'),
                sourceId: Value(documentId),
                libelle: Value(libelle),
                userId: actingUser.id,
              ),
            );
      }

      await _logAudit(actingUser.id, 'VALIDATE', documentId);
    });
  }

  /// Cancels a validated Bon d'entrée in full: creates a Retour fournisseur
  /// mirroring its lines, takes the stock back out (rule 1 — never below
  /// zero), and reverses the supplier debt (Crédit) or refunds the cash
  /// (Espèces). Restricted to ADMIN/GERANT, like the rest of Achats.
  Future<int> createReturn({required User actingUser, required int bonEntreeId}) async {
    _requireManager(actingUser);
    return _db.transaction(() async {
      final original = await (_db.select(_db.documents)..where((d) => d.id.equals(bonEntreeId))).getSingle();
      if (original.type != _docType) {
        throw StateError("Seul un bon d'entrée peut être annulé par un retour.");
      }
      if (original.statut != 'VALIDATED') {
        throw StateError("Seul un bon d'entrée validé peut être annulé.");
      }
      final alreadyReturned = await (_db.select(_db.documents)
            ..where((d) => d.type.equals(_returnDocType) & d.avoirOfId.equals(bonEntreeId)))
          .getSingleOrNull();
      if (alreadyReturned != null) {
        throw StateError("Ce bon d'entrée a déjà fait l'objet d'un retour.");
      }

      final lines = await (_db.select(_db.documentLines)..where((l) => l.documentId.equals(bonEntreeId))).get();
      await _requireSufficientStock(lines);

      final now = DateTime.now();
      final annee = original.date.year;

      final existing = await (_db.select(_db.numbering)
            ..where((n) => n.docType.equals(_returnDocType) & n.annee.equals(annee)))
          .getSingleOrNull();
      final nextNumber = (existing?.lastNumber ?? 0) + 1;
      await _db.into(_db.numbering).insertOnConflictUpdate(
            NumberingCompanion.insert(docType: _returnDocType, annee: annee, lastNumber: Value(nextNumber)),
          );

      final returnId = await _db.into(_db.documents).insert(
            DocumentsCompanion.insert(
              type: _returnDocType,
              numero: Value(nextNumber),
              annee: annee,
              date: now,
              tiersType: 'FOURNISSEUR',
              tiersId: original.tiersId,
              statut: const Value('VALIDATED'),
              paymentMode: Value(original.paymentMode),
              totalHt: Value(original.totalHt),
              totalTva: Value(original.totalTva),
              totalTtc: Value(original.totalTtc),
              avoirOfId: Value(bonEntreeId),
              createdBy: actingUser.id,
            ),
          );

      for (final line in lines) {
        await _db.into(_db.documentLines).insert(
              DocumentLinesCompanion.insert(
                documentId: returnId,
                produitId: line.produitId,
                designation: line.designation,
                quantite: line.quantite,
                prixUnitaire: line.prixUnitaire,
                tvaRate: line.tvaRate,
                totalHt: line.totalHt,
              ),
            );
        await _db.into(_db.stockMovements).insert(
              StockMovementsCompanion.insert(
                produitId: line.produitId,
                type: 'OUT',
                quantite: line.quantite,
                date: now,
                documentId: Value(returnId),
                note: const Value('Retour fournisseur'),
              ),
            );
      }

      final libelle = "Retour fournisseur n° $nextNumber/$annee (annule bon d'entrée n° ${original.numero}/${original.annee})";
      if (original.paymentMode == 'Crédit') {
        await _db.into(_db.tiersMovements).insert(
              TiersMovementsCompanion.insert(
                tiersType: 'FOURNISSEUR',
                tiersId: original.tiersId,
                date: now,
                credit: Value(original.totalTtc),
                sourceType: const Value('RETOUR_ACHAT'),
                sourceId: Value(returnId),
                libelle: Value(libelle),
              ),
            );
      } else if (original.paymentMode == 'Espèces') {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: now,
                type: 'IN',
                montant: original.totalTtc,
                sourceType: const Value('RETOUR_ACHAT'),
                sourceId: Value(returnId),
                libelle: Value(libelle),
                userId: actingUser.id,
              ),
            );
      }

      await _logAudit(actingUser.id, 'RETOUR', returnId);
      return returnId;
    });
  }

  /// Blocks the return if any product's real stock can't cover what's
  /// about to leave (rule 1 — stock must never go negative), e.g. when
  /// part of the delivery was already resold before the return is made.
  Future<void> _requireSufficientStock(List<DocumentLine> lines) async {
    final requested = <int, double>{};
    for (final line in lines) {
      requested[line.produitId] = (requested[line.produitId] ?? 0) + line.quantite;
    }

    final shortages = <String>[];
    for (final entry in requested.entries) {
      final produit = await (_db.select(_db.produits)..where((p) => p.id.equals(entry.key))).getSingle();
      final movements = await (_db.select(_db.stockMovements)..where((m) => m.produitId.equals(entry.key))).get();
      final current = computeCurrentStock(
        stockInitial: produit.stockInitial,
        movements: [for (final m in movements) StockMovementAmount(type: m.type, quantite: m.quantite)],
      );
      if (entry.value > current) {
        shortages.add('${produit.designation} (disponible : ${_formatQty(current)}, demandé : ${_formatQty(entry.value)})');
      }
    }

    if (shortages.isNotEmpty) {
      throw StateError('Stock insuffisant pour ce retour : ${shortages.join(', ')}.');
    }
  }

  String _formatQty(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toString();

  Future<void> _replaceLines(int documentId, List<AchatLineInput> lines) async {
    await (_db.delete(_db.documentLines)..where((l) => l.documentId.equals(documentId))).go();
    for (final line in lines) {
      await _db.into(_db.documentLines).insert(
            DocumentLinesCompanion.insert(
              documentId: documentId,
              produitId: line.produitId,
              designation: line.designation,
              quantite: line.quantite,
              prixUnitaire: line.prixUnitaire,
              tvaRate: line.tvaRate,
              totalHt: computeLineTotalHt(line.quantite, line.prixUnitaire),
            ),
          );
    }
  }

  List<DocumentLineAmount> _asAmounts(List<AchatLineInput> lines) => [
        for (final l in lines)
          DocumentLineAmount(quantite: l.quantite, prixUnitaire: l.prixUnitaire, tvaRate: l.tvaRate),
      ];

  void _requireLines(List<AchatLineInput> lines) {
    if (lines.isEmpty) {
      throw StateError('Le bon doit contenir au moins une ligne.');
    }
  }

  void _requirePaymentMode(String paymentMode) {
    if (!achatPaymentModes.contains(paymentMode)) {
      throw ArgumentError('Mode de paiement invalide : $paymentMode');
    }
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  Future<void> _logAudit(int userId, String action, int documentId) {
    return _db.into(_db.auditLog).insert(
          AuditLogCompanion.insert(
            userId: Value(userId),
            action: action,
            entity: const Value('documents'),
            entityId: Value(documentId),
          ),
        );
  }
}
