import 'package:etahadi/core/utils/next_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nextSequentialCode', () {
    test('starts at 001 when there are no existing codes', () {
      expect(nextSequentialCode(const [], 'ELV-'), 'ELV-001');
    });

    test('increments past the highest existing number', () {
      final codes = ['ELV-001', 'ELV-002', 'ELV-003', 'ELV-004', 'ELV-005'];
      expect(nextSequentialCode(codes, 'ELV-'), 'ELV-006');
    });

    test('ignores codes with a different prefix', () {
      final codes = ['CLI-001', 'CLI-009'];
      expect(nextSequentialCode(codes, 'ELV-'), 'ELV-001');
    });

    test('ignores gaps and only cares about the maximum', () {
      final codes = ['ELV-001', 'ELV-050', 'ELV-012'];
      expect(nextSequentialCode(codes, 'ELV-'), 'ELV-051');
    });

    test('ignores codes that do not match the numeric suffix pattern', () {
      final codes = ['ELV-001', 'ELV-ABC', 'ELV-'];
      expect(nextSequentialCode(codes, 'ELV-'), 'ELV-002');
    });

    test('widens the padding once the count passes 999', () {
      final codes = ['ELV-999'];
      expect(nextSequentialCode(codes, 'ELV-'), 'ELV-1000');
    });
  });
}
