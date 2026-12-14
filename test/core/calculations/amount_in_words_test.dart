import 'package:etahadi/core/calculations/amount_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('numberToFrenchWords', () {
    final cases = <int, String>{
      0: 'zéro',
      1: 'un',
      15: 'quinze',
      17: 'dix-sept',
      20: 'vingt',
      21: 'vingt et un',
      29: 'vingt-neuf',
      60: 'soixante',
      70: 'soixante-dix',
      71: 'soixante et onze',
      77: 'soixante-dix-sept',
      80: 'quatre-vingts',
      81: 'quatre-vingt-un',
      90: 'quatre-vingt-dix',
      91: 'quatre-vingt-onze',
      99: 'quatre-vingt-dix-neuf',
      100: 'cent',
      101: 'cent un',
      200: 'deux cents',
      203: 'deux cent trois',
      999: 'neuf cent quatre-vingt-dix-neuf',
      1000: 'mille',
      1001: 'mille un',
      2000: 'deux mille',
      2021: 'deux mille vingt et un',
      1000000: 'un million',
      2000000: 'deux millions',
      1000100: 'un million cent',
      1234567: 'un million deux cent trente-quatre mille cinq cent soixante-sept',
    };

    cases.forEach((input, expected) {
      test('$input -> "$expected"', () {
        expect(numberToFrenchWords(input), expected);
      });
    });

    test('rejects negative numbers and numbers above the supported range', () {
      expect(() => numberToFrenchWords(-1), throwsArgumentError);
      expect(() => numberToFrenchWords(1000000000), throwsArgumentError);
    });
  });

  group('amountInWordsDzd', () {
    test('capitalizes the first word and names dinars/centimes', () {
      expect(amountInWordsDzd(320050), 'Trois mille deux cents dinars algériens et cinquante centimes');
    });

    test('singular dinar/centime when the amount is exactly 1', () {
      expect(amountInWordsDzd(101), 'Un dinar algérien et un centime');
    });

    test('omits the centimes clause when there are none', () {
      expect(amountInWordsDzd(100000), 'Mille dinars algériens');
    });

    test('rejects a negative amount', () {
      expect(() => amountInWordsDzd(-1), throwsArgumentError);
    });
  });
}
