/// Droit de timbre: a configurable bracket table, never a hard-coded rate
/// (CLAUDE.md rule 5). Applied only when payment mode is Espèces.
library;

/// One row of `tax_brackets` (type = 'TIMBRE'), reduced to what the
/// calculation needs. Amounts are centimes.
class TimbreBracket {
  const TimbreBracket({required this.minAmount, this.maxAmount, required this.rate});

  final int minAmount;
  final int? maxAmount;
  final double rate;
}

/// Finds the bracket whose [minAmount, maxAmount] range contains [amount]
/// and applies its rate. Returns 0 if [amount] is not positive or no
/// bracket matches.
int computeTimbre(int amount, List<TimbreBracket> brackets) {
  if (amount <= 0) return 0;
  for (final bracket in brackets) {
    final withinMax = bracket.maxAmount == null || amount <= bracket.maxAmount!;
    if (amount >= bracket.minAmount && withinMax) {
      return (amount * bracket.rate).round();
    }
  }
  return 0;
}
