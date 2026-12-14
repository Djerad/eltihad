import 'package:etahadi/core/calculations/milk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeCollectionGap', () {
    test('positive when more was collected than delivered', () {
      expect(computeCollectionGap(totalCollected: 500, totalDelivered: 420), 80);
    });

    test('zero when collected equals delivered', () {
      expect(computeCollectionGap(totalCollected: 300, totalDelivered: 300), 0);
    });

    test('negative when more was delivered than collected (e.g. stock carried over)', () {
      expect(computeCollectionGap(totalCollected: 100, totalDelivered: 150), -50);
    });
  });

  group('computeMilkStatementNet', () {
    test('subtracts the outstanding feed debt from milk value plus bonuses', () {
      final net = computeMilkStatementNet(montantLait: 500000, primes: 20000, outstandingDebit: 150000);
      expect(net, 370000);
    });

    test('a negative outstanding debit (prior unpaid credit) increases the net due', () {
      final net = computeMilkStatementNet(montantLait: 500000, primes: 0, outstandingDebit: -10000);
      expect(net, 510000);
    });

    test('can go negative when feed debt exceeds milk value', () {
      final net = computeMilkStatementNet(montantLait: 100000, primes: 0, outstandingDebit: 150000);
      expect(net, -50000);
    });
  });
}
