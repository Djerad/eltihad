import 'package:etahadi/core/calculations/bank_transfer_eligibility.dart';
import 'package:flutter_test/flutter_test.dart';

BeneficiaryCandidate _candidate({
  int eleveurId = 1,
  String nom = 'Éleveur Test',
  int statementId = 1,
  String? rib = '00123456789012345678',
  int montant = 100000,
}) =>
    BeneficiaryCandidate(
      eleveurId: eleveurId,
      nom: nom,
      statementId: statementId,
      rib: rib,
      montant: montant,
      montantLait: montant,
      primes: 0,
      deductionAliments: 0,
    );

void main() {
  group('evaluateBeneficiaryEligibility', () {
    test('a candidate with a valid RIB and positive amount is eligible', () {
      final result = evaluateBeneficiaryEligibility(candidates: [_candidate()], alreadyExportedStatementIds: {});
      expect(result.single.isEligible, isTrue);
      expect(result.single.reasons, isEmpty);
    });

    test('missing RIB excludes the candidate', () {
      final result =
          evaluateBeneficiaryEligibility(candidates: [_candidate(rib: null)], alreadyExportedStatementIds: {});
      expect(result.single.isEligible, isFalse);
      expect(result.single.reasons, contains(BeneficiaryExclusionReason.missingRib));
    });

    test('a RIB with the wrong number of digits excludes the candidate', () {
      final result =
          evaluateBeneficiaryEligibility(candidates: [_candidate(rib: '12345')], alreadyExportedStatementIds: {});
      expect(result.single.reasons, contains(BeneficiaryExclusionReason.invalidRib));
    });

    test('zero or negative net amount excludes the candidate', () {
      final zero = evaluateBeneficiaryEligibility(candidates: [_candidate(montant: 0)], alreadyExportedStatementIds: {});
      final negative =
          evaluateBeneficiaryEligibility(candidates: [_candidate(montant: -500)], alreadyExportedStatementIds: {});
      expect(zero.single.reasons, contains(BeneficiaryExclusionReason.zeroOrNegativeAmount));
      expect(negative.single.reasons, contains(BeneficiaryExclusionReason.zeroOrNegativeAmount));
    });

    test('a statement already present in a non-rejected export excludes the candidate', () {
      final result = evaluateBeneficiaryEligibility(
        candidates: [_candidate(statementId: 42)],
        alreadyExportedStatementIds: {42},
      );
      expect(result.single.reasons, contains(BeneficiaryExclusionReason.alreadyExported));
    });

    test('two candidates sharing the same valid RIB are BOTH excluded, not blocking the rest of the batch', () {
      const sharedRib = '00123456789012345678';
      final result = evaluateBeneficiaryEligibility(
        candidates: [
          _candidate(eleveurId: 1, statementId: 1, rib: sharedRib),
          _candidate(eleveurId: 2, statementId: 2, rib: sharedRib),
          _candidate(eleveurId: 3, statementId: 3, rib: '00000000000000000099'),
        ],
        alreadyExportedStatementIds: {},
      );

      expect(result[0].reasons, contains(BeneficiaryExclusionReason.duplicateRib));
      expect(result[1].reasons, contains(BeneficiaryExclusionReason.duplicateRib));
      // The third beneficiary, unaffected by the clash, still goes through.
      expect(result[2].isEligible, isTrue);
    });

    test('a candidate can be excluded for more than one reason at once', () {
      final result =
          evaluateBeneficiaryEligibility(candidates: [_candidate(rib: null, montant: 0)], alreadyExportedStatementIds: {});
      expect(result.single.reasons, containsAll([
        BeneficiaryExclusionReason.missingRib,
        BeneficiaryExclusionReason.zeroOrNegativeAmount,
      ]));
    });
  });
}
