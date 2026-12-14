import 'package:drift/drift.dart';

import '../../core/calculations/document_totals.dart';
import '../../core/calculations/stock_calculations.dart';
import '../../core/calculations/timbre.dart';
import '../../database/app_database.dart';

/// Valid sale document types (CLAUDE.md Phase 3). Independent document
/// types sharing the same numbering/stock/totals machinery — not a
/// BL-then-Facture pipeline.
const venteTypes = ['FACTURE', 'BL'];

/// Valid values for `documents.payment_mode` on a sale.
const paymentModes = ['Espèces', 'Chèque', 'Virement', 'Crédit'];

/// One line to create/replace on a draft sale. `designation` is captured
/// from the product at save time (CLAUDE.md rule 4).
class VenteLineInput {
  const VenteLineInput({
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

/// A sale document with its client name, for the list screen.
class VenteSummary {
  const VenteSummary({required this.document, required this.clientNom});

  final Document document;
  final String clientNom;
}

class _Totals {
  const _Totals({required this.totalHt, required this.totalTva, required this.timbre, required this.totalTtc});

  final int totalHt;
  final int totalTva;
  final int timbre;
  final int totalTtc;
}

/// Sales (Facture/BL) with lines, payment mode, numbering, and the
/// resulting stock/ledger movements. Unlike achats/produits/stock, this is
/// open to CAISSIER — "data entry only (milk, sales, expenses)" per
/// CLAUDE.md roles — except cancelling via Avoir, which is reserved to
/// ADMIN/GERANT like any other reversing action.
class VentesService {
  VentesService(this._db);

  final AppDatabase _db;

  Stream<List<VenteSummary>> watchAll() {
    final query = _db.select(_db.documents).join([
      innerJoin(_db.clients, _db.clients.id.equalsExp(_db.documents.tiersId)),
    ])
      ..where(_db.documents.type.isIn(['FACTURE', 'BL', 'AVOIR']))
      ..orderBy([OrderingTerm.desc(_db.documents.date)]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              VenteSummary(document: row.readTable(_db.documents), clientNom: row.readTable(_db.clients).nom),
          ],
        );
  }

  Stream<List<DocumentLine>> watchLines(int documentId) {
    final query = _db.select(_db.documentLines)
      ..where((l) => l.documentId.equals(documentId))
      ..orderBy([(l) => OrderingTerm.asc(l.id)]);
    return query.watch();
  }

  /// The AVOIR cancelling [factureId], if one exists.
  Stream<Document?> watchAvoirFor(int factureId) {
    final query = _db.select(_db.documents)
      ..where((d) => d.type.equals('AVOIR') & d.avoirOfId.equals(factureId));
    return query.watchSingleOrNull();
  }

  Future<int> createDraft({
    required User actingUser,
    required String type,
    required int clientId,
    required DateTime date,
    required String paymentMode,
    String? vehiculeMatricule,
    String? chauffeur,
    required List<VenteLineInput> lines,
  }) async {
    _requireType(type);
    _requireLines(lines);
    final totals = await _computeTotals(lines, paymentMode);

    return _db.transaction(() async {
      final documentId = await _db.into(_db.documents).insert(
            DocumentsCompanion.insert(
              type: type,
              annee: date.year,
              date: date,
              tiersType: 'CLIENT',
              tiersId: clientId,
              paymentMode: Value(paymentMode),
              totalHt: Value(totals.totalHt),
              totalTva: Value(totals.totalTva),
              timbre: Value(totals.timbre),
              totalTtc: Value(totals.totalTtc),
              vehiculeMatricule: Value(_blankToNull(vehiculeMatricule)),
              chauffeur: Value(_blankToNull(chauffeur)),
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
    required int clientId,
    required DateTime date,
    required String paymentMode,
    String? vehiculeMatricule,
    String? chauffeur,
    required List<VenteLineInput> lines,
  }) async {
    _requireLines(lines);
    final totals = await _computeTotals(lines, paymentMode);

    await _db.transaction(() async {
      final doc = await (_db.select(_db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      if (doc.statut != 'DRAFT') {
        throw StateError('Seul un brouillon peut être modifié.');
      }
      await (_db.update(_db.documents)..where((d) => d.id.equals(documentId))).write(
            DocumentsCompanion(
              date: Value(date),
              annee: Value(date.year),
              tiersId: Value(clientId),
              paymentMode: Value(paymentMode),
              totalHt: Value(totals.totalHt),
              totalTva: Value(totals.totalTva),
              timbre: Value(totals.timbre),
              totalTtc: Value(totals.totalTtc),
              vehiculeMatricule: Value(_blankToNull(vehiculeMatricule)),
              chauffeur: Value(_blankToNull(chauffeur)),
            ),
          );
      await _replaceLines(documentId, lines);
    });
  }

  Future<void> deleteDraft({required User actingUser, required int documentId}) async {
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

  /// Assigns the sequential number (per type/year), decrements stock, and
  /// records the ledger/cash effect of the payment mode.
  Future<void> validate({required User actingUser, required int documentId}) async {
    await _db.transaction(() async {
      final doc = await (_db.select(_db.documents)..where((d) => d.id.equals(documentId))).getSingle();
      if (doc.statut != 'DRAFT') {
        throw StateError('Seul un brouillon peut être validé.');
      }
      final lines =
          await (_db.select(_db.documentLines)..where((l) => l.documentId.equals(documentId))).get();
      if (lines.isEmpty) {
        throw StateError('Le document doit contenir au moins une ligne.');
      }

      await _requireSufficientStock(lines);

      final existing = await (_db.select(_db.numbering)
            ..where((n) => n.docType.equals(doc.type) & n.annee.equals(doc.annee)))
          .getSingleOrNull();
      final nextNumber = (existing?.lastNumber ?? 0) + 1;
      await _db.into(_db.numbering).insertOnConflictUpdate(
            NumberingCompanion.insert(docType: doc.type, annee: doc.annee, lastNumber: Value(nextNumber)),
          );

      await (_db.update(_db.documents)..where((d) => d.id.equals(documentId))).write(
            DocumentsCompanion(numero: Value(nextNumber), statut: const Value('VALIDATED')),
          );

      for (final line in lines) {
        await _db.into(_db.stockMovements).insert(
              StockMovementsCompanion.insert(
                produitId: line.produitId,
                type: 'OUT',
                quantite: line.quantite,
                date: doc.date,
                documentId: Value(documentId),
              ),
            );
      }

      final libelle = 'Vente ${doc.type} n° $nextNumber/${doc.annee}';
      if (doc.paymentMode == 'Crédit') {
        await _db.into(_db.tiersMovements).insert(
              TiersMovementsCompanion.insert(
                tiersType: doc.tiersType,
                tiersId: doc.tiersId,
                date: doc.date,
                debit: Value(doc.totalTtc),
                sourceType: const Value('VENTE'),
                sourceId: Value(documentId),
                libelle: Value(libelle),
              ),
            );
      } else if (doc.paymentMode == 'Espèces') {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: doc.date,
                type: 'IN',
                montant: doc.totalTtc,
                sourceType: const Value('VENTE'),
                sourceId: Value(documentId),
                libelle: Value(libelle),
                userId: actingUser.id,
              ),
            );
      }

      await _logAudit(actingUser.id, 'VALIDATE', documentId);
    });
  }

  /// Cancels a validated FACTURE in full: creates an AVOIR mirroring its
  /// lines, puts the stock back, and reverses the client's debt (Crédit)
  /// or refunds the cash (Espèces). Restricted to ADMIN/GERANT.
  Future<int> createAvoir({required User actingUser, required int factureId}) async {
    _requireManager(actingUser);
    return _db.transaction(() async {
      final original = await (_db.select(_db.documents)..where((d) => d.id.equals(factureId))).getSingle();
      if (original.type != 'FACTURE') {
        throw StateError('Seule une facture peut être annulée par un avoir.');
      }
      if (original.statut != 'VALIDATED') {
        throw StateError('Seule une facture validée peut être annulée.');
      }
      final alreadyCancelled = await (_db.select(_db.documents)
            ..where((d) => d.type.equals('AVOIR') & d.avoirOfId.equals(factureId)))
          .getSingleOrNull();
      if (alreadyCancelled != null) {
        throw StateError('Cette facture a déjà été annulée.');
      }

      final lines =
          await (_db.select(_db.documentLines)..where((l) => l.documentId.equals(factureId))).get();
      final now = DateTime.now();
      final annee = original.date.year;

      final existing = await (_db.select(_db.numbering)
            ..where((n) => n.docType.equals('AVOIR') & n.annee.equals(annee)))
          .getSingleOrNull();
      final nextNumber = (existing?.lastNumber ?? 0) + 1;
      await _db.into(_db.numbering).insertOnConflictUpdate(
            NumberingCompanion.insert(docType: 'AVOIR', annee: annee, lastNumber: Value(nextNumber)),
          );

      final avoirId = await _db.into(_db.documents).insert(
            DocumentsCompanion.insert(
              type: 'AVOIR',
              numero: Value(nextNumber),
              annee: annee,
              date: now,
              tiersType: original.tiersType,
              tiersId: original.tiersId,
              statut: const Value('VALIDATED'),
              paymentMode: Value(original.paymentMode),
              totalHt: Value(original.totalHt),
              totalTva: Value(original.totalTva),
              timbre: Value(original.timbre),
              totalTtc: Value(original.totalTtc),
              avoirOfId: Value(factureId),
              createdBy: actingUser.id,
            ),
          );

      for (final line in lines) {
        await _db.into(_db.documentLines).insert(
              DocumentLinesCompanion.insert(
                documentId: avoirId,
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
                type: 'IN',
                quantite: line.quantite,
                date: now,
                documentId: Value(avoirId),
                note: const Value('Retour avoir'),
              ),
            );
      }

      final libelle = 'Annulation facture n° ${original.numero}/${original.annee}';
      if (original.paymentMode == 'Crédit') {
        await _db.into(_db.tiersMovements).insert(
              TiersMovementsCompanion.insert(
                tiersType: original.tiersType,
                tiersId: original.tiersId,
                date: now,
                credit: Value(original.totalTtc),
                sourceType: const Value('AVOIR'),
                sourceId: Value(avoirId),
                libelle: Value(libelle),
              ),
            );
      } else if (original.paymentMode == 'Espèces') {
        await _db.into(_db.cashMovements).insert(
              CashMovementsCompanion.insert(
                date: now,
                type: 'OUT',
                montant: original.totalTtc,
                sourceType: const Value('AVOIR'),
                sourceId: Value(avoirId),
                libelle: Value(libelle),
                userId: actingUser.id,
              ),
            );
      }

      await _logAudit(actingUser.id, 'AVOIR', avoirId, details: 'Annulation de la facture $factureId');
      return avoirId;
    });
  }

  Future<_Totals> _computeTotals(List<VenteLineInput> lines, String paymentMode) async {
    final base = computeDocumentTotals([
      for (final l in lines) DocumentLineAmount(quantite: l.quantite, prixUnitaire: l.prixUnitaire, tvaRate: l.tvaRate),
    ]);
    var timbre = 0;
    if (paymentMode == 'Espèces') {
      final brackets = await (_db.select(_db.taxBrackets)
            ..where((t) => t.type.equals('TIMBRE'))
            ..orderBy([(t) => OrderingTerm.asc(t.minAmount)]))
          .get();
      timbre = computeTimbre(
        base.totalHt + base.totalTva,
        [for (final b in brackets) TimbreBracket(minAmount: b.minAmount, maxAmount: b.maxAmount, rate: b.rate)],
      );
    }
    return _Totals(
      totalHt: base.totalHt,
      totalTva: base.totalTva,
      timbre: timbre,
      totalTtc: base.totalHt + base.totalTva + timbre,
    );
  }

  Future<void> _replaceLines(int documentId, List<VenteLineInput> lines) async {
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

  /// Blocks validation if any product's real stock (computed from
  /// `stock_movements`, rule 1) can't cover what this document is about
  /// to take out — a sale must never push stock negative. Lines for the
  /// same product are summed first, so a document that splits one
  /// product across two lines is checked against the combined quantity.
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
      throw StateError('Stock insuffisant : ${shortages.join(', ')}.');
    }
  }

  String _formatQty(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toString();

  void _requireType(String type) {
    if (!venteTypes.contains(type)) {
      throw ArgumentError('Type de document invalide : $type');
    }
  }

  void _requireLines(List<VenteLineInput> lines) {
    if (lines.isEmpty) {
      throw StateError('Le document doit contenir au moins une ligne.');
    }
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  String? _blankToNull(String? value) => (value == null || value.trim().isEmpty) ? null : value.trim();

  Future<void> _logAudit(int userId, String action, int documentId, {String? details}) {
    return _db.into(_db.auditLog).insert(
          AuditLogCompanion.insert(
            userId: Value(userId),
            action: action,
            entity: const Value('documents'),
            entityId: Value(documentId),
            details: Value(details),
          ),
        );
  }
}
