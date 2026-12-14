import 'package:etahadi/core/calculations/rib.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isValidRib', () {
    test('accepts exactly 20 numeric digits', () {
      expect(isValidRib('00123456789012345678'), isTrue);
    });

    test('rejects fewer than 20 digits', () {
      expect(isValidRib('1234567890123456789'), isFalse);
    });

    test('rejects more than 20 digits', () {
      expect(isValidRib('123456789012345678901'), isFalse);
    });

    test('rejects a RIB containing letters', () {
      expect(isValidRib('0012345678901234567A'), isFalse);
    });

    test('accepts a RIB starting with zero (leading zeros preserved as a string)', () {
      const rib = '00000000001234567890';
      expect(isValidRib(rib), isTrue);
      // The whole point of keeping it a String: no leading zero is lost.
      expect(rib.length, 20);
    });

    test('rejects blank input', () {
      expect(isValidRib(''), isFalse);
    });
  });
}
