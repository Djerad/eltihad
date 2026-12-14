import 'package:etahadi/core/calculations/finance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeCashBalance', () {
    test('sums IN and subtracts OUT', () {
      final balance = computeCashBalance(const [
        CashMovementAmount(type: 'IN', montant: 500000),
        CashMovementAmount(type: 'OUT', montant: 120000),
        CashMovementAmount(type: 'IN', montant: 30000),
      ]);
      expect(balance, 410000);
    });

    test('zero for an empty list', () {
      expect(computeCashBalance(const []), 0);
    });
  });

  group('computeTiersBalance', () {
    test('positive balance means the third party owes the coop', () {
      final balance = computeTiersBalance(const [
        TiersMovementAmount(debit: 80000, credit: 0),
        TiersMovementAmount(debit: 0, credit: 20000),
      ]);
      expect(balance, 60000);
    });

    test('negative balance means the coop owes the third party', () {
      final balance = computeTiersBalance(const [
        TiersMovementAmount(debit: 10000, credit: 0),
        TiersMovementAmount(debit: 0, credit: 50000),
      ]);
      expect(balance, -40000);
    });
  });

  group('computeMilkMargin', () {
    test('delivery revenue minus collection cost', () {
      expect(computeMilkMargin(deliveryRevenue: 500000, collectionCost: 420000), 80000);
    });
  });

  group('turnover / profit formulas', () {
    test('computeTurnover adds feed sales and milk margin', () {
      expect(computeTurnover(feedSalesHt: 1000000, milkMargin: 80000), 1080000);
    });

    test('computeGrossProfit subtracts COGS from sales', () {
      expect(computeGrossProfit(salesHt: 1000000, cogs: 650000), 350000);
    });

    test('computeNetProfit subtracts expenses from gross profit', () {
      expect(computeNetProfit(grossProfit: 350000, expenses: 120000), 230000);
    });

    test('net profit can go negative when expenses exceed gross profit', () {
      expect(computeNetProfit(grossProfit: 100000, expenses: 150000), -50000);
    });
  });
}
