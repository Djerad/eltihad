import 'package:etahadi/core/calculations/timbre.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeTimbre', () {
    test('applies the matching bracket rate (default 1%, unbounded)', () {
      final timbre = computeTimbre(100000, const [TimbreBracket(minAmount: 0, rate: 0.01)]);
      expect(timbre, 1000);
    });

    test('picks the bracket whose range contains the amount', () {
      const brackets = [
        TimbreBracket(minAmount: 0, maxAmount: 10000, rate: 0),
        TimbreBracket(minAmount: 10001, maxAmount: 100000, rate: 0.01),
        TimbreBracket(minAmount: 100001, rate: 0.02),
      ];
      expect(computeTimbre(5000, brackets), 0);
      expect(computeTimbre(50000, brackets), 500);
      expect(computeTimbre(200000, brackets), 4000);
    });

    test('returns 0 for a non-positive amount or when no bracket matches', () {
      expect(computeTimbre(0, const [TimbreBracket(minAmount: 0, rate: 0.01)]), 0);
      expect(computeTimbre(-100, const [TimbreBracket(minAmount: 0, rate: 0.01)]), 0);
      expect(computeTimbre(100, const [TimbreBracket(minAmount: 200, rate: 0.01)]), 0);
    });
  });
}
