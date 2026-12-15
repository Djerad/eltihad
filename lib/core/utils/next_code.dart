/// Suggests the next sequential code for a `<prefix>NNN` numbering scheme
/// (e.g. 'ELV-006' after 'ELV-001'..'ELV-005'): the highest existing
/// numeric suffix after [prefix], incremented by one. Falls back to 1 when
/// nothing matches. Padded to 3 digits, widening automatically past 999 so
/// the number is never truncated.
///
/// This only suggests a starting value for the code field — the user can
/// still change it before saving, and the real uniqueness check stays the
/// database `UNIQUE` constraint (see `eleveurs_service.dart` /
/// `clients_service.dart`).
String nextSequentialCode(Iterable<String> existingCodes, String prefix) {
  final pattern = RegExp('^${RegExp.escape(prefix)}(\\d+)\$');
  var maxNumber = 0;
  for (final code in existingCodes) {
    final match = pattern.firstMatch(code);
    if (match == null) continue;
    final number = int.tryParse(match.group(1)!) ?? 0;
    if (number > maxNumber) maxNumber = number;
  }
  final next = maxNumber + 1;
  final width = next.toString().length > 3 ? next.toString().length : 3;
  return '$prefix${next.toString().padLeft(width, '0')}';
}
