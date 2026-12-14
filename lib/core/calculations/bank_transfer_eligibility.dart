import 'rib.dart';

/// Why a beneficiary candidate was excluded from a bank transfer export.
/// Pure data — the UI maps these to French labels.
enum BeneficiaryExclusionReason {
  missingRib,
  invalidRib,
  duplicateRib,
  zeroOrNegativeAmount,
  alreadyExported,
}

/// One breeder's validated milk statement, reduced to what eligibility
/// needs. [montant] is the statement's authoritative `net` (already
/// computed by `computeMilkStatementNet`/`LaitService` — never
/// recomputed here).
class BeneficiaryCandidate {
  const BeneficiaryCandidate({
    required this.eleveurId,
    required this.nom,
    required this.statementId,
    required this.rib,
    required this.montant,
    required this.montantLait,
    required this.primes,
    required this.deductionAliments,
  });

  final int eleveurId;
  final String nom;
  final int statementId;
  final String? rib;
  final int montant;
  final int montantLait;
  final int primes;
  final int deductionAliments;
}

/// A candidate with its eligibility verdict, ready for the validation
/// report / eligibility table.
class BeneficiaryEligibility {
  const BeneficiaryEligibility({required this.candidate, required this.reasons});

  final BeneficiaryCandidate candidate;

  /// Empty means eligible. A candidate can fail for more than one reason
  /// at once (e.g. missing RIB AND zero amount) — all are reported.
  final List<BeneficiaryExclusionReason> reasons;

  bool get isEligible => reasons.isEmpty;
}

/// Evaluates every [candidates] entry against the export rules (section 6):
/// a valid 20-digit RIB, a strictly positive net amount, no RIB shared by
/// two candidates in the same batch (both are excluded, not just one —
/// the cooperative can't tell which one the RIB actually belongs to), and
/// not already included in an earlier non-rejected export
/// ([alreadyExportedStatementIds]).
List<BeneficiaryEligibility> evaluateBeneficiaryEligibility({
  required List<BeneficiaryCandidate> candidates,
  required Set<int> alreadyExportedStatementIds,
}) {
  final ribCounts = <String, int>{};
  for (final c in candidates) {
    final rib = c.rib;
    if (rib != null && isValidRib(rib)) {
      ribCounts[rib] = (ribCounts[rib] ?? 0) + 1;
    }
  }

  return [
    for (final c in candidates)
      BeneficiaryEligibility(
        candidate: c,
        reasons: [
          if (c.rib == null || c.rib!.trim().isEmpty) BeneficiaryExclusionReason.missingRib,
          if (c.rib != null && c.rib!.trim().isNotEmpty && !isValidRib(c.rib!))
            BeneficiaryExclusionReason.invalidRib,
          if (c.rib != null && isValidRib(c.rib!) && (ribCounts[c.rib!] ?? 0) > 1)
            BeneficiaryExclusionReason.duplicateRib,
          if (c.montant <= 0) BeneficiaryExclusionReason.zeroOrNegativeAmount,
          if (alreadyExportedStatementIds.contains(c.statementId)) BeneficiaryExclusionReason.alreadyExported,
        ],
      ),
  ];
}
