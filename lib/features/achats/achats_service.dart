import 'package:drift/drift.dart';

import '../../core/calculations/document_totals.dart';
import '../../database/app_database.dart';

const _docType = 'BON_ENTREE';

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
      ..where(_db.documents.type.equals(_docType))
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

  Future<int> createDraft({
    required User actingUser,
    required int fournisseurId,
    required DateTime date,
    required List<AchatLineInput> lines,
  }) async {
    _requireManager(actingUser);
    _requireLines(lines);
    final totals = computeDocumentTotals(_asAmounts(lines));

    return _db.transaction(() async {
      final documentId = await _db.into(_db.documents).insert(
            DocumentsCompanion.insert(
              type: _docType,
              annee: date.year,
              date: date,
              tiersType: 'FOURNISSEUR',
              tiersId: fournisseurId,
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
    required List<AchatLineInput> lines,
  }) async {
    _requireManager(actingUser);
    _requireLines(lines);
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
      await _logAudit(actingUser.id, 'VALIDATE', documentId);
    });
  }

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
