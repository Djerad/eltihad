import 'package:etahadi/core/calculations/finance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeCashBalance', () {
    test('sums IN and subtracts OUT', () {
      final balance = computeCashBalance(const [
        CashMovementAmount(type: 'IN', montant: 5000),
        CashMovementAmount(type: 'OUT', montant: 1200),
        CashMovementAmount(type: 'IN', montant: 300),
      ]);
      expect(balance, 4100);
    });

    test('zero for an empty list', () {
      expect(computeCashBalance(const []), 0);
    });
  });

  group('computeTiersBalance', () {
    test('positive balance means the third party owes the coop', () {
      final balance = computeTiersBalance(const [
        TiersMovementAmount(debit: 800, credit: 0),
        TiersMovementAmount(debit: 0, credit: 200),
      ]);
      expect(balance, 600);
    });

    test('negative balance means the coop owes the third party', () {
      final balance = computeTiersBalance(const [
        TiersMovementAmount(debit: 100, credit: 0),
        TiersMovementAmount(debit: 0, credit: 500),
      ]);
      expect(balance, -400);
    });
  });

  group('computeMilkMargin', () {
    test('delivery revenue minus collection cost', () {
      expect(computeMilkMargin(deliveryRevenue: 5000, collectionCost: 4200), 800);
    });
  });

  group('turnover / profit formulas', () {
    test('computeTurnover adds feed sales and milk margin', () {
      expect(computeTurnover(feedSalesHt: 10000, milkMargin: 800), 10800);
    });

    test('computeGrossProfit subtracts COGS from sales', () {
      expect(computeGrossProfit(salesHt: 10000, cogs: 6500), 3500);
    });

    test('computeNetProfit subtracts expenses from gross profit', () {
      expect(computeNetProfit(grossProfit: 3500, expenses: 1200), 2300);
    });

    test('net profit can go negative when expenses exceed gross profit', () {
      expect(computeNetProfit(grossProfit: 1000, expenses: 1500), -500);
    });
  });
}
