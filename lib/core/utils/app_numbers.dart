import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Intl, NumberFormat;

/// Formateo y lectura de números/importes de la app.
///
/// - Mostrar: separadores del idioma y "€" detrás (es: "1.234,50 €",
///   en: "1,234.50 €"), igual que en los textos traducidos.
/// - Leer: tolerante con la puntuación que escriba el usuario.
abstract final class AppNumbers {
  static String _locale(String? locale) =>
      Intl.canonicalizedLocale(locale ?? Intl.getCurrentLocale());

  /// "1.234,50" (es) / "1,234.50" (en).
  static String amount(double value, {String? locale}) =>
      NumberFormat('#,##0.00', _locale(locale)).format(value);

  /// "1.234,50 €".
  static String money(double value, {String? locale}) =>
      '${amount(value, locale: locale)} €';

  /// A partir de aquí (sin incluirlo) una cifra se puede abreviar.
  static const double shortThreshold = 10000;

  /// Cifra abreviada para cuando la entera no cabe (ver `FitAmount`): por
  /// encima de 10.000 en miles con 2 decimales ("10,01 mil" / "10.01 K") y
  /// desde un millón en millones con 3 ("1,001 mill" / "1.001 M").
  /// Null si no hace falta abreviar. Donde se cobra o se decide va la exacta.
  static String? _short(double value, String? locale) {
    final abs = value.abs();
    if (abs <= shortThreshold) return null;
    final loc = _locale(locale);
    final spanish = loc.startsWith('es');
    // 999.999 redondearía a "1.000,00 mil": ya se escribe en millones
    if (abs < 999995) {
      final text = NumberFormat('0.00', loc).format(value / 1000);
      return '$text ${spanish ? 'mil' : 'K'}';
    }
    final text = NumberFormat('#,##0.000', loc).format(value / 1000000);
    return '$text ${spanish ? 'mill' : 'M'}';
  }

  /// [amount] abreviado si es muy grande: "10,01 mil".
  static String amountShort(double value, {String? locale}) =>
      _short(value, locale) ?? amount(value, locale: locale);

  /// [money] abreviado si es muy grande: "10,01 mil €".
  static String moneyShort(double value, {String? locale}) =>
      '${amountShort(value, locale: locale)} €';

  /// Cantidad entera, abreviada si es muy grande: "84" / "12,35 mil".
  static String countShort(int value, {String? locale}) =>
      _short(value.toDouble(), locale) ?? '$value';

  /// Marca del eje del gráfico, sin ceros de más ("200 €", "15.000 €"). Con
  /// [short], cuando no caben enteras, en miles ya desde 1.000 ("1,5 mil €",
  /// "2 mill €").
  static String axisMoney(double value, {String? locale, bool short = false}) {
    final loc = _locale(locale);
    final spanish = loc.startsWith('es');
    final abs = value.abs();
    String f(String pattern, double v) => NumberFormat(pattern, loc).format(v);
    if (short && abs >= 1000000) {
      return '${f('0.###', value / 1000000)} ${spanish ? 'mill' : 'M'} €';
    }
    if (short && abs >= 1000) {
      return '${f('0.##', value / 1000)} ${spanish ? 'mil' : 'K'} €';
    }
    return '${f('#,##0.#', value)} €';
  }

  /// Valor para rellenar un campo editable: sin miles ("1234,50").
  static String input(double value, {String? locale}) =>
      NumberFormat('0.00', _locale(locale)).format(value);

  /// "75 %" / "12,5 %".
  static String percent(double value, {String? locale, int maxDecimals = 0}) {
    final pattern = maxDecimals == 0 ? '0' : '0.${'#' * maxDecimals}';
    return '${NumberFormat(pattern, _locale(locale)).format(value)} %';
  }

  /// Lee un decimal aceptando coma o punto como separador decimal y
  /// separadores de miles: "12,5", "12.5", "1.234,56", "1,234.56", "12 €".
  ///
  /// Regla para un único separador seguido de exactamente 3 cifras
  /// ("1.250"): se interpreta como miles (1250), salvo que la parte entera
  /// sea 0 ("0,125" → 0.125). Devuelve null si no es un número o si pasa
  /// de [maxValue] (p. ej. un 1 con 999 ceros, que sería infinito).
  static double? parseDecimal(String? input) {
    if (input == null) return null;
    var s = input.replaceAll(RegExp(r'[^0-9,.\-]'), '');
    final negative = s.startsWith('-');
    s = s.replaceAll('-', '');
    if (s.isEmpty || !s.contains(RegExp(r'[0-9]'))) return null;

    final lastComma = s.lastIndexOf(',');
    final lastDot = s.lastIndexOf('.');
    String? decimalSep;
    if (lastComma >= 0 && lastDot >= 0) {
      decimalSep = lastComma > lastDot ? ',' : '.';
    } else if (lastComma >= 0 || lastDot >= 0) {
      final sep = lastComma >= 0 ? ',' : '.';
      final occurrences = sep.allMatches(s).length;
      final sepIndex = s.lastIndexOf(sep);
      final digitsAfter = s.length - sepIndex - 1;
      final integerPart = s.substring(0, sepIndex);
      final looksLikeThousands =
          occurrences > 1 ||
          (digitsAfter == 3 && integerPart.isNotEmpty && integerPart != '0');
      decimalSep = looksLikeThousands ? null : sep;
    }

    var integerPart = s;
    var fraction = '';
    if (decimalSep != null) {
      final i = s.lastIndexOf(decimalSep);
      integerPart = s.substring(0, i);
      fraction = s.substring(i + 1);
    }
    // Los separadores de miles van antes del decimal, y el separador decimal
    // no puede usarse también como separador de miles ("1,2.3,4")
    if (fraction.contains(RegExp(r'[,.]'))) return null;
    if (decimalSep != null && integerPart.contains(decimalSep)) return null;
    integerPart = integerPart.replaceAll(RegExp(r'[,.]'), '');

    final value = double.tryParse(
      '${integerPart.isEmpty ? '0' : integerPart}'
      '${fraction.isEmpty ? '' : '.$fraction'}',
    );
    if (value == null || !value.isFinite || value > maxValue) return null;
    return negative ? -value : value;
  }

  /// Lee un entero tolerante ("1.200", "12", "12,0"). Null si tiene decimales.
  static int? parseInt(String? input) {
    final value = parseDecimal(input);
    if (value == null || value != value.roundToDouble()) return null;
    return value.round();
  }

  /// Mayor valor que se puede escribir en un campo numérico (precios,
  /// costes, unidades, importes): 9.999.999,99. Más allá no es un dato real y
  /// rompería cálculos y diseño.
  static const double maxValue = 9999999.99;

  /// Mayor cantidad entera que admite un campo de unidades.
  static const int maxInteger = 9999999;

  /// Caracteres máximos de un campo decimal ("-9.999.999,99" y algo de margen)
  /// y de uno entero ("9.999.999").
  static const int _maxDecimalChars = 14;
  static const int _maxIntegerChars = 9;

  /// Solo deja escribir cifras y separadores (coma, punto).
  static final List<TextInputFormatter> decimalInputFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    LengthLimitingTextInputFormatter(_maxDecimalChars),
  ];

  /// Como [decimalInputFormatters] pero deja escribir el signo menos
  /// (ajustes que suben o bajan, p. ej. −10 %).
  static final List<TextInputFormatter> signedDecimalInputFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]')),
    LengthLimitingTextInputFormatter(_maxDecimalChars),
  ];

  static const TextInputType signedDecimalKeyboard =
      TextInputType.numberWithOptions(decimal: true, signed: true);

  /// Cantidades enteras. Deja pasar los separadores para que [parseInt]
  /// rechace "2.5" con error en vez de quitar el punto y guardar 25.
  static final List<TextInputFormatter> integerInputFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    LengthLimitingTextInputFormatter(_maxIntegerChars),
  ];

  static const TextInputType decimalKeyboard = TextInputType.numberWithOptions(
    decimal: true,
  );
}

/// Atajos con el idioma de la pantalla actual.
extension AppNumbersContext on BuildContext {
  String get _numberLocale => Localizations.localeOf(this).toString();

  /// "1.234,50 €"
  String money(double value) => AppNumbers.money(value, locale: _numberLocale);

  /// "1.234,50" (para textos traducidos que ya llevan "€").
  String amount(double value) =>
      AppNumbers.amount(value, locale: _numberLocale);

  /// "10,01 mil €": abreviado desde 10.000, para cuando no cabe entero.
  String moneyShort(double value) =>
      AppNumbers.moneyShort(value, locale: _numberLocale);

  /// "10,01 mil" (para textos traducidos que ya llevan "€").
  String amountShort(double value) =>
      AppNumbers.amountShort(value, locale: _numberLocale);

  /// "12,35 mil": abreviada desde 10.000, para cuando no cabe entera.
  String countShort(int value) =>
      AppNumbers.countShort(value, locale: _numberLocale);

  /// "1234,50" para rellenar campos editables.
  String amountInput(double value) =>
      AppNumbers.input(value, locale: _numberLocale);

  String percent(double value, {int maxDecimals = 0}) => AppNumbers.percent(
    value,
    locale: _numberLocale,
    maxDecimals: maxDecimals,
  );
}
