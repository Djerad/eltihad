/// French spelling of amounts, for the invoice mention ("Arrêté la
/// présente facture à la somme de…", CLAUDE.md Phase 3). Classic
/// (pre-1990) French spelling: "et" takes spaces around it, every other
/// compound below 100 is hyphenated; "vingt"/"cent" drop their plural 's'
/// when followed by another number; "mille" is invariable and never
/// preceded by "un".
library;

const _units = [
  'zéro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', 'neuf',
];
const _teens = ['dix', 'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize'];
const _tensWords = {20: 'vingt', 30: 'trente', 40: 'quarante', 50: 'cinquante', 60: 'soixante'};

/// Spells out [n] (0 to 999 999 999) in French words.
String numberToFrenchWords(int n) {
  if (n < 0 || n > 999999999) {
    throw ArgumentError('Nombre hors limites : $n');
  }
  if (n == 0) return 'zéro';

  final millions = n ~/ 1000000;
  final afterMillions = n % 1000000;
  final thousands = afterMillions ~/ 1000;
  final rest = afterMillions % 1000;

  final parts = <String>[];
  if (millions > 0) {
    parts.add(millions == 1 ? 'un million' : '${_wordsUnder1000(millions)} millions');
  }
  if (thousands > 0) {
    parts.add(thousands == 1 ? 'mille' : '${_wordsUnder1000(thousands)} mille');
  }
  if (rest > 0) {
    parts.add(_wordsUnder1000(rest));
  }
  return parts.join(' ');
}

String _wordsUnder1000(int n) {
  if (n < 100) return _wordsUnder100(n);
  final hundreds = n ~/ 100;
  final rem = n % 100;
  final hundredsWord = hundreds == 1 ? 'cent' : '${_units[hundreds]} cent${rem == 0 ? 's' : ''}';
  return rem == 0 ? hundredsWord : '$hundredsWord ${_wordsUnder100(rem)}';
}

String _wordsUnder100(int n) {
  if (n < 10) return _units[n];
  if (n < 17) return _teens[n - 10];
  if (n < 20) return 'dix-${_units[n - 10]}';
  if (n < 70) {
    final tensWord = _tensWords[(n ~/ 10) * 10]!;
    final rem = n % 10;
    if (rem == 0) return tensWord;
    if (rem == 1) return '$tensWord et un';
    return '$tensWord-${_units[rem]}';
  }
  if (n < 80) {
    final rem = n - 60; // 10..19
    return rem == 11 ? 'soixante et onze' : 'soixante-${_wordsUnder100(rem)}';
  }
  // 80..99
  final rem = n - 80;
  if (rem == 0) return 'quatre-vingts';
  if (rem < 10) return 'quatre-vingt-${_units[rem]}';
  if (rem < 17) return 'quatre-vingt-${_teens[rem - 10]}';
  return 'quatre-vingt-dix-${_units[rem - 10]}';
}

/// Spells out a DZD amount (stored as centimes) for the printed invoice
/// mention, e.g. "Trois mille deux cents dinars algériens et cinquante
/// centimes".
String amountInWordsDzd(int centimes) {
  if (centimes < 0) {
    throw ArgumentError('Le montant ne peut pas être négatif.');
  }
  final dinars = centimes ~/ 100;
  final centimesRest = centimes % 100;

  final words = numberToFrenchWords(dinars);
  final buffer = StringBuffer()
    ..write(words[0].toUpperCase())
    ..write(words.substring(1))
    ..write(dinars == 1 ? ' dinar algérien' : ' dinars algériens');

  if (centimesRest > 0) {
    buffer
      ..write(' et ')
      ..write(numberToFrenchWords(centimesRest))
      ..write(centimesRest == 1 ? ' centime' : ' centimes');
  }
  return buffer.toString();
}
