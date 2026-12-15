/// Pure milk math (CLAUDE.md Phase 4): the collection/delivery gap, and
/// the breeder statement's net amount — milk value + bonuses minus the
/// outstanding feed-credit balance (rule 6's automatic compensation —
/// المقاصة — once the milk credit is posted to the same ledger).
library;

/// Collected minus delivered, over the same period. Positive means more
/// was collected from breeders than handed over to dairies.
double computeCollectionGap({required double totalCollected, required double totalDelivered}) =>
    totalCollected - totalDelivered;

/// `montantLait` and `primes` are what the coop now owes the breeder for
/// this period; `outstandingDebit` is their current feed-credit balance
/// (debit - credit so far, in whole dinars — can be negative if they're
/// already in credit from an unpaid prior period, which only increases
/// what's due now).
int computeMilkStatementNet({
  required int montantLait,
  required int primes,
  required int outstandingDebit,
}) =>
    montantLait + primes - outstandingDebit;
