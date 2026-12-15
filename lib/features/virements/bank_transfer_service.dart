import 'package:drift/drift.dart';

import '../../core/calculations/bank_transfer_eligibility.dart';
import '../../core/exporters/bank_transfer_export_config.dart';
import '../../core/exporters/bank_transfer_exporter.dart';
import '../../core/exporters/bank_transfer_line.dart';
import '../../database/app_database.dart';
import '../lait/lait_service.dart';

/// One generated export, with its lines resolved for the export-history
/// detail view.
class BankTransferExportDetail {
  const BankTransferExportDetail({required this.export, required this.lines});

  final BankTransferExport export;
  final List<BankTransferExportLine> lines;
}

/// One row of the export-history table: the export plus the name of the
/// administrator who generated it (CLAUDE.md section 7: "Administrator
/// who generated it").
class BankTransferExportSummary {
  const BankTransferExportSummary({required this.export, required this.createdByName});

  final BankTransferExport export;
  final String createdByName;
}

/// Bank transfer management ("Virements bancaires"): computes which
/// breeders are eligible to be paid by transfer for a given milk
/// statement period, generates a CPA export file, and tracks the export
/// through to bank confirmation.
///
/// This service NEVER recomputes a breeder's payable amount — it only
/// reads `MilkStatement.net`, the amount already produced by
/// `LaitService`/`computeMilkStatementNet` once a statement is
/// `VALIDATED` (CLAUDE.md rule 2's "closed" equivalent for statements).
/// It also never marks a statement paid by itself: that only happens via
/// [confirmExport], which delegates to the existing
/// `LaitService.recordPayment` — generating or downloading a file is
/// explicitly not proof of payment.
class BankTransferService {
  BankTransferService(this._db);

  final AppDatabase _db;

  static const _openStatuses = {'GENERATED', 'DOWNLOADED', 'SUBMITTED'};

  // ---------------------------------------------------------------------
  // Eligibility
  // ---------------------------------------------------------------------

  /// Every `VALIDATED` milk statement whose period matches exactly
  /// [periodStart]/[periodEnd], joined to its breeder, run through the
  /// export rules (section 6): valid RIB, positive net amount, no RIB
  /// shared with another candidate in the same batch, not already part
  /// of an earlier non-rejected export.
  Future<List<BeneficiaryEligibility>> computeEligibility({
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    final rows = await (_db.select(_db.milkStatements).join([
      innerJoin(_db.eleveurs, _db.eleveurs.id.equalsExp(_db.milkStatements.eleveurId)),
    ])
          ..where(_db.milkStatements.statut.equals('VALIDATED') &
              _db.milkStatements.periodStart.equals(periodStart) &
              _db.milkStatements.periodEnd.equals(periodEnd)))
        .get();

    final candidates = [
      for (final row in rows)
        BeneficiaryCandidate(
          eleveurId: row.readTable(_db.eleveurs).id,
          nom: '${row.readTable(_db.eleveurs).nom} ${row.readTable(_db.eleveurs).prenom ?? ''}'.trim(),
          statementId: row.readTable(_db.milkStatements).id,
          rib: row.readTable(_db.eleveurs).rib,
          montant: row.readTable(_db.milkStatements).net,
          montantLait: row.readTable(_db.milkStatements).montantLait,
          primes: row.readTable(_db.milkStatements).primes,
          deductionAliments: row.readTable(_db.milkStatements).deductionAliments,
        ),
    ];

    final alreadyExported = await _statementIdsInNonRejectedExports();
    return evaluateBeneficiaryEligibility(candidates: candidates, alreadyExportedStatementIds: alreadyExported);
  }

  Future<Set<int>> _statementIdsInNonRejectedExports() async {
    final rows = await (_db.select(_db.bankTransferExportLines).join([
      innerJoin(
        _db.bankTransferExports,
        _db.bankTransferExports.id.equalsExp(_db.bankTransferExportLines.exportId),
      ),
    ])
          ..where(_db.bankTransferExports.statut.isNotValue('REJECTED')))
        .get();
    return rows.map((r) => r.readTable(_db.bankTransferExportLines).statementId).toSet();
  }

  // ---------------------------------------------------------------------
  // Export generation
  // ---------------------------------------------------------------------

  /// Snapshots every currently-eligible beneficiary into a new export
  /// (status `GENERATED`) and returns its id. Re-validates eligibility
  /// one last time inside the transaction so nothing changed between the
  /// screen's preview and this call can slip through.
  Future<int> generateExport({
    required User actingUser,
    required DateTime periodStart,
    required DateTime periodEnd,
    required String format,
  }) async {
    _requireManager(actingUser);
    return _db.transaction(() async {
      final eligibility = await computeEligibility(periodStart: periodStart, periodEnd: periodEnd);
      final eligible = eligibility.where((e) => e.isEligible).toList();
      if (eligible.isEmpty) {
        throw StateError('Aucun bénéficiaire éligible pour cette période.');
      }

      final total = eligible.fold<int>(0, (sum, e) => sum + e.candidate.montant);
      final reference = await _nextReference(periodStart.year);

      final exportId = await _db.into(_db.bankTransferExports).insert(
            BankTransferExportsCompanion.insert(
              reference: reference,
              periodStart: periodStart,
              periodEnd: periodEnd,
              createdBy: actingUser.id,
              format: format,
              beneficiaryCount: eligible.length,
              totalAmount: total,
            ),
          );

      for (final e in eligible) {
        await _db.into(_db.bankTransferExportLines).insert(
              BankTransferExportLinesCompanion.insert(
                exportId: exportId,
                eleveurId: e.candidate.eleveurId,
                statementId: e.candidate.statementId,
                beneficiaireNom: e.candidate.nom,
                rib: e.candidate.rib!,
                montant: e.candidate.montant,
              ),
            );
      }

      await _logAudit(
        actingUser.id,
        'GENERATE',
        'bank_transfer_exports',
        exportId,
        details: 'Export $reference : ${eligible.length} bénéficiaire(s), $total centimes',
      );
      return exportId;
    });
  }

  Future<String> _nextReference(int annee) async {
    const docType = 'VIREMENT';
    final existing =
        await (_db.select(_db.numbering)..where((n) => n.docType.equals(docType) & n.annee.equals(annee)))
            .getSingleOrNull();
    final nextNumber = (existing?.lastNumber ?? 0) + 1;
    await _db.into(_db.numbering).insertOnConflictUpdate(
          NumberingCompanion.insert(docType: docType, annee: annee, lastNumber: Value(nextNumber)),
        );
    return 'VIR-${nextNumber.toString().padLeft(4, '0')}/$annee';
  }

  /// Builds the file bytes for an already-generated export, using its
  /// stored `format` to pick the exporter. Does not change the export's
  /// status (see [markDownloaded]).
  Future<Uint8List> buildExportFile(int exportId) async {
    final export = await (_db.select(_db.bankTransferExports)..where((e) => e.id.equals(exportId))).getSingle();
    final lines = await (_db.select(_db.bankTransferExportLines)..where((l) => l.exportId.equals(exportId))).get();

    final transferLines = [
      for (final l in lines) BankTransferLine(beneficiaryName: l.beneficiaireNom, rib: l.rib, montantDa: l.montant),
    ];
    final exporter = export.format == 'TXT' ? const TxtBankTransferExporter() : const CsvBankTransferExporter();
    return exporter.build(transferLines, const BankTransferExportConfig());
  }

  String exporterFileExtension(String format) =>
      format == 'TXT' ? const TxtBankTransferExporter().fileExtension : const CsvBankTransferExporter().fileExtension;

  // ---------------------------------------------------------------------
  // Status workflow (file generation is NOT proof of payment)
  // ---------------------------------------------------------------------

  Future<void> markDownloaded(int exportId) async {
    await (_db.update(_db.bankTransferExports)..where((e) => e.id.equals(exportId))).write(
          const BankTransferExportsCompanion(statut: Value('DOWNLOADED')),
        );
  }

  Future<void> markSubmitted({required User actingUser, required int exportId}) async {
    _requireManager(actingUser);
    await _db.transaction(() async {
      final export = await _getOpenExport(exportId);
      await (_db.update(_db.bankTransferExports)..where((e) => e.id.equals(export.id))).write(
            const BankTransferExportsCompanion(statut: Value('SUBMITTED')),
          );
      await _logAudit(actingUser.id, 'SUBMIT', 'bank_transfer_exports', exportId);
    });
  }

  /// The only place a bank transfer export causes a payment: records the
  /// actual cash-out/ledger movement for every one of its lines via the
  /// existing `LaitService.recordPayment`, then marks the export
  /// `CONFIRMED`. ADMIN only, per the sensitivity of this action.
  ///
  /// If any underlying statement is no longer `VALIDATED` (e.g. someone
  /// already paid it outside this flow), `recordPayment` throws and the
  /// whole confirmation is rolled back — this is what prevents an
  /// accidental duplicate payment, reusing the guard that already exists
  /// on the statement itself rather than re-implementing it here.
  Future<void> confirmExport({required User actingUser, required int exportId}) async {
    _requireAdmin(actingUser);
    await _db.transaction(() async {
      final export = await _getOpenExport(exportId);
      final lines = await (_db.select(_db.bankTransferExportLines)..where((l) => l.exportId.equals(export.id))).get();

      final laitService = LaitService(_db);
      for (final line in lines) {
        // A bank transfer export never moves cash-register money — see
        // LaitService.recordPayment's "Espèces only" convention.
        await laitService.recordPayment(
          actingUser: actingUser,
          statementId: line.statementId,
          paymentMode: 'Virement',
        );
      }

      await (_db.update(_db.bankTransferExports)..where((e) => e.id.equals(export.id))).write(
            const BankTransferExportsCompanion(statut: Value('CONFIRMED')),
          );
      await _logAudit(
        actingUser.id,
        'CONFIRM',
        'bank_transfer_exports',
        exportId,
        details: '${lines.length} paiement(s) enregistré(s)',
      );
    });
  }

  Future<void> rejectExport({required User actingUser, required int exportId}) async {
    _requireAdmin(actingUser);
    await _db.transaction(() async {
      final export = await (_db.select(_db.bankTransferExports)..where((e) => e.id.equals(exportId))).getSingle();
      if (export.statut == 'CONFIRMED') {
        throw StateError('Un virement déjà confirmé par la banque ne peut pas être rejeté.');
      }
      await (_db.update(_db.bankTransferExports)..where((e) => e.id.equals(exportId))).write(
            const BankTransferExportsCompanion(statut: Value('REJECTED')),
          );
      await _logAudit(actingUser.id, 'REJECT', 'bank_transfer_exports', exportId);
    });
  }

  Future<BankTransferExport> _getOpenExport(int exportId) async {
    final export = await (_db.select(_db.bankTransferExports)..where((e) => e.id.equals(exportId))).getSingle();
    if (!_openStatuses.contains(export.statut)) {
      throw StateError('Cet export ne peut plus être modifié (statut : ${export.statut}).');
    }
    return export;
  }

  // ---------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------

  Stream<List<BankTransferExportSummary>> watchExports() {
    final query = _db.select(_db.bankTransferExports).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.bankTransferExports.createdBy)),
    ])
      ..orderBy([OrderingTerm.desc(_db.bankTransferExports.createdAt)]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              BankTransferExportSummary(
                export: row.readTable(_db.bankTransferExports),
                createdByName: row.readTable(_db.users).fullName,
              ),
          ],
        );
  }

  Future<BankTransferExportDetail> loadExportDetail(int exportId) async {
    final export = await (_db.select(_db.bankTransferExports)..where((e) => e.id.equals(exportId))).getSingle();
    final lines = await (_db.select(_db.bankTransferExportLines)..where((l) => l.exportId.equals(exportId))).get();
    return BankTransferExportDetail(export: export, lines: lines);
  }

  // ---------------------------------------------------------------------
  // Permissions / audit
  // ---------------------------------------------------------------------

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }

  void _requireAdmin(User actingUser) {
    if (actingUser.role != 'ADMIN') {
      throw StateError('Action réservée aux administrateurs.');
    }
  }

  Future<void> _logAudit(int userId, String action, String entity, int entityId, {String? details}) {
    return _db.into(_db.auditLog).insert(
          AuditLogCompanion.insert(
            userId: Value(userId),
            action: action,
            entity: Value(entity),
            entityId: Value(entityId),
            details: Value(details),
          ),
        );
  }
}
