import 'package:etahadi/core/calculations/timbre.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeTimbre', () {
    test('applies the matching bracket rate (default 1%, unbounded)', () {
      final timbre = computeTimbre(1000, const [TimbreBracket(minAmount: 0, rate: 0.01)]);
      expect(timbre, 10);
    });

    test('picks the bracket whose range contains the amount', () {
      const brackets = [
        TimbreBracket(minAmount: 0, maxAmount: 100, rate: 0),
        TimbreBracket(minAmount: 101, maxAmount: 1000, rate: 0.01),
        TimbreBracket(minAmount: 1001, rate: 0.02),
      ];
      expect(computeTimbre(50, brackets), 0);
      expect(computeTimbre(500, brackets), 5);
      expect(computeTimbre(2000, brackets), 40);
    });

    test('returns 0 for a non-positive amount or when no bracket matches', () {
      expect(computeTimbre(0, const [TimbreBracket(minAmount: 0, rate: 0.01)]), 0);
      expect(computeTimbre(-100, const [TimbreBracket(minAmount: 0, rate: 0.01)]), 0);
      expect(computeTimbre(100, const [TimbreBracket(minAmount: 200, rate: 0.01)]), 0);
    });
  });
}
