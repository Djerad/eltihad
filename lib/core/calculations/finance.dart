/// Pure finance math (CLAUDE.md Phase 5): cash balance, a third party's
/// ledger balance, and the dashboard's turnover/profit formulas. All
/// amounts are centimes (rule 7); balances/sums are never stored, only
/// computed from `cash_movements`/`tiers_movements` (same principle as
/// stock, rule 1).
library;

/// One row of `cash_movements`, reduced to what the calculation needs.
class CashMovementAmount {
  const CashMovementAmount({required this.type, required this.montant});

  /// IN / OUT.
  final String type;
  final int montant;
}

/// Current cash on hand = sum(IN) - sum(OUT).
int computeCashBalance(List<CashMovementAmount> movements) {
  var balance = 0;
  for (final m in movements) {
    balance += m.type == 'IN' ? m.montant : -m.montant;
  }
  return balance;
}

/// One row of `tiers_movements`, reduced to what the calculation needs.
class TiersMovementAmount {
  const TiersMovementAmount({required this.debit, required this.credit});

  final int debit;
  final int credit;
}

/// A third party's running balance = sum(debit) - sum(credit). Positive
/// means they owe the coop (a créance); negative means the coop owes them.
int computeTiersBalance(List<TiersMovementAmount> movements) {
  var balance = 0;
  for (final m in movements) {
    balance += m.debit - m.credit;
  }
  return balance;
}

/// Milk's contribution to turnover: what dairies paid minus what breeders
/// were paid for the raw milk, over the same period.
int computeMilkMargin({required int deliveryRevenue, required int collectionCost}) =>
    deliveryRevenue - collectionCost;

/// Turnover = feed sales (HT) + milk margin.
int computeTurnover({required int feedSalesHt, required int milkMargin}) => feedSalesHt + milkMargin;

/// Gross profit = sales (HT) - cost of goods sold.
int computeGrossProfit({required int salesHt, required int cogs}) => salesHt - cogs;

/// Net profit = gross profit - expenses.
int computeNetProfit({required int grossProfit, required int expenses}) => grossProfit - expenses;
