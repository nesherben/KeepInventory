import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';

void main() {
  group('AppNumbers.parseDecimal', () {
    final cases = <String, double?>{
      '12': 12,
      '12,5': 12.5,
      '12.5': 12.5,
      '12,50': 12.5,
      '0,125': 0.125,
      '.5': 0.5,
      ',5': 0.5,
      '12,': 12,
      '1.234,56': 1234.56,
      '1,234.56': 1234.56,
      '1.234.567,8': 1234567.8,
      '1 234,56': 1234.56,
      '1.250': 1250, // un separador + 3 cifras = miles
      '1,250': 1250,
      '1.234.567': 1234567,
      '12 €': 12,
      '€ 8,90': 8.9,
      '-3,5': -3.5,
      '': null,
      'abc': null,
      ',': null,
      '1,2.3,4': null, // separadores mezclados sin sentido
    };
    cases.forEach((input, expected) {
      test('"$input" -> $expected', () {
        final result = AppNumbers.parseDecimal(input);
        if (expected == null) {
          expect(result, isNull);
        } else {
          expect(result, closeTo(expected, 1e-9));
        }
      });
    });

    test('null input', () => expect(AppNumbers.parseDecimal(null), isNull));
  });

  group('AppNumbers.parseInt', () {
    test('accepts thousands separators and integral decimals', () {
      expect(AppNumbers.parseInt('12'), 12);
      expect(AppNumbers.parseInt('1.200'), 1200);
      expect(AppNumbers.parseInt('12,0'), 12);
    });

    test('rejects fractions and garbage', () {
      expect(AppNumbers.parseInt('12,5'), isNull);
      expect(AppNumbers.parseInt('x'), isNull);
    });
  });

  group('AppNumbers formatting', () {
    test('Spanish uses comma decimals and dot thousands', () {
      expect(AppNumbers.money(1234.5, locale: 'es'), '1.234,50 €');
      expect(AppNumbers.money(8, locale: 'es'), '8,00 €');
      expect(AppNumbers.amount(0.5, locale: 'es'), '0,50');
      expect(AppNumbers.input(1234.5, locale: 'es'), '1234,50');
      expect(AppNumbers.percent(12.5, locale: 'es', maxDecimals: 1), '12,5 %');
    });

    test('English uses dot decimals and comma thousands', () {
      expect(AppNumbers.money(1234.5, locale: 'en'), '1,234.50 €');
      expect(AppNumbers.input(1234.5, locale: 'en'), '1234.50');
      expect(AppNumbers.percent(75, locale: 'en'), '75 %');
    });

    test('negative amounts', () {
      expect(AppNumbers.money(-3.2, locale: 'es'), '-3,20 €');
    });

    test('formatted values parse back to the same number', () {
      for (final locale in ['es', 'en']) {
        for (final v in [0.0, 0.5, 8.9, 1234.56, 99999.99]) {
          expect(
            AppNumbers.parseDecimal(AppNumbers.money(v, locale: locale)),
            closeTo(v, 1e-9),
            reason: '$locale $v',
          );
          expect(
            AppNumbers.parseDecimal(AppNumbers.input(v, locale: locale)),
            closeTo(v, 1e-9),
          );
        }
      }
    });
  });

  // Un 1 con 999 ceros es infinito: ni se guarda como "∞ €" ni rompe parseInt
  group('AppNumbers límite', () {
    test('números desorbitados no son válidos', () {
      final huge = '1${'0' * 999}';
      expect(AppNumbers.parseDecimal(huge), isNull);
      expect(AppNumbers.parseInt(huge), isNull);
      expect(AppNumbers.parseDecimal('-$huge'), isNull);
      expect(AppNumbers.parseDecimal('10000000'), isNull);
      expect(AppNumbers.parseInt('10.000.000'), isNull);
    });

    test('el máximo sí es válido', () {
      expect(AppNumbers.parseDecimal('9.999.999,99'), 9999999.99);
      expect(AppNumbers.parseInt('9.999.999'), 9999999);
      expect(AppNumbers.parseDecimal('-9999999,99'), -9999999.99);
    });

    test('los campos no dejan escribir de más', () {
      TextEditingValue run(List<TextInputFormatter> f, String text) => f.fold(
        TextEditingValue.empty,
        (old, fmt) => fmt.formatEditUpdate(
          old,
          TextEditingValue(
            text: old == TextEditingValue.empty ? text : old.text,
          ),
        ),
      );
      final huge = '1${'0' * 999}';
      expect(run(AppNumbers.decimalInputFormatters, huge).text.length, 14);
      expect(run(AppNumbers.integerInputFormatters, huge).text.length, 9);
      expect(run(AppNumbers.decimalInputFormatters, '-5').text, '5');
    });
  });

  group('cifras abreviadas (CORE-037)', () {
    String es(double v) => AppNumbers.moneyShort(v, locale: 'es');
    String en(double v) => AppNumbers.moneyShort(v, locale: 'en');

    test('hasta 10.000 incluido va la cifra exacta', () {
      expect(es(12.5), '12,50 €');
      expect(es(9999.99), '9.999,99 €');
      expect(es(10000), '10.000,00 €');
      expect(en(10000), '10,000.00 €');
    });

    test('miles y millones con 2 decimales, siempre', () {
      expect(es(10010), '10,01 mil €');
      expect(en(10010), '10.01 K €');
      expect(es(20000), '20,00 mil €');
      expect(es(1247000), '1,25 mill €');
      expect(en(1247000), '1.25 M €');
      expect(es(2000000), '2,00 mill €');
    });

    test('no se ve nunca «1000,00 mil»', () {
      expect(es(999994.99), '999,99 mil €');
      expect(es(999995), '1,00 mill €');
    });

    test('negativos y cantidades', () {
      expect(es(-10010), '-10,01 mil €');
      expect(AppNumbers.countShort(84, locale: 'es'), '84');
      expect(AppNumbers.countShort(10000, locale: 'es'), '10000');
      expect(AppNumbers.countShort(12345, locale: 'es'), '12,35 mil');
    });

    test('eje del gráfico: sin ceros de más', () {
      expect(AppNumbers.axisMoney(200, locale: 'es'), '200 €');
      expect(AppNumbers.axisMoney(15000, locale: 'es'), '15.000 €');
      String short(double v, String locale) =>
          AppNumbers.axisMoney(v, locale: locale, short: true);
      expect(short(200, 'es'), '200 €');
      expect(short(1500, 'es'), '1,5 mil €');
      expect(short(20000, 'en'), '20 K €');
      expect(short(2000000, 'es'), '2 mill €');
      expect(short(1250000, 'es'), '1,25 mill €');
    });
  });
}
