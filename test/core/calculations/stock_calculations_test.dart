import 'package:etahadi/core/calculations/stock_calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeCurrentStock', () {
    test('equals stock_initial when there are no movements', () {
      expect(computeCurrentStock(stockInitial: 100, movements: []), 100);
    });

    test('adds IN movements and subtracts OUT movements', () {
      final current = computeCurrentStock(
        stockInitial: 100,
        movements: const [
          StockMovementAmount(type: 'IN', quantite: 50),
          StockMovementAmount(type: 'OUT', quantite: 30),
          StockMovementAmount(type: 'IN', quantite: 10),
        ],
      );
      expect(current, 130);
    });

    test('applies ADJUST with its own sign, positive or negative', () {
      final current = computeCurrentStock(
        stockInitial: 100,
        movements: const [
          StockMovementAmount(type: 'ADJUST', quantite: -5),
          StockMovementAmount(type: 'ADJUST', quantite: 2),
        ],
      );
      expect(current, 97);
    });

    test('throws on an unknown movement type', () {
      expect(
        () => computeCurrentStock(
          stockInitial: 0,
          movements: const [StockMovementAmount(type: 'BOGUS', quantite: 1)],
        ),
        throwsArgumentError,
      );
    });
  });

  group('isBelowMinStock', () {
    test('true when current is at or below the minimum', () {
      expect(isBelowMinStock(current: 5, stockMin: 5), isTrue);
      expect(isBelowMinStock(current: 4, stockMin: 5), isTrue);
    });

    test('false above the minimum', () {
      expect(isBelowMinStock(current: 6, stockMin: 5), isFalse);
    });
  });
}
