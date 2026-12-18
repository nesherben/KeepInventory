/// Códigos de barras de productos y packs (INV-015): normalizar, reconocer
/// EAN-13/UPC-A y generar un EAN-13 de uso interno. Lógica pura.
abstract final class ItemBarcode {
  /// Texto recortado; vacío = sin código (null).
  static String? normalize(String? raw) {
    final value = raw?.trim() ?? '';
    return value.isEmpty ? null : value;
  }

  /// Clave para comparar códigos: sin espacios alrededor y en mayúsculas.
  /// Un UPC-A de 12 cifras y el mismo número como EAN-13 con un 0 delante
  /// cuentan como el mismo código (cámaras y lectores dan uno u otro).
  static String key(String code) {
    final value = code.trim().toUpperCase();
    if (isUpcA(value)) return '0$value';
    return value;
  }

  /// ¿[a] y [b] son el mismo código? (null o vacío nunca coincide)
  static bool sameCode(String? a, String? b) {
    final x = normalize(a);
    final y = normalize(b);
    return x != null && y != null && key(x) == key(y);
  }

  static final _digits = RegExp(r'^\d+$');

  /// Dígito de control EAN/UPC de [digits] (sin el dígito de control).
  static int checkDigit(String digits) {
    var sum = 0;
    // Desde la derecha: posiciones impares ×3, pares ×1
    for (var i = 0; i < digits.length; i++) {
      final d = digits.codeUnitAt(digits.length - 1 - i) - 48;
      sum += i.isEven ? d * 3 : d;
    }
    return (10 - sum % 10) % 10;
  }

  static bool _validEanUpc(String code, int length) =>
      code.length == length &&
      _digits.hasMatch(code) &&
      checkDigit(code.substring(0, length - 1)) ==
          code.codeUnitAt(length - 1) - 48;

  /// EAN-13 con dígito de control válido.
  static bool isEan13(String code) => _validEanUpc(code, 13);

  /// UPC-A (12 cifras) con dígito de control válido.
  static bool isUpcA(String code) => _validEanUpc(code, 12);

  /// EAN-13 de circulación restringida (empieza por 2: reservado a uso
  /// interno de tiendas, no choca con productos comerciales):
  /// `2` + tipo (par = producto, impar = pack) + id en 10 cifras + control.
  /// Si ya lo usa otro artículo ([taken]), prueba el siguiente tipo libre.
  static String generate({
    required bool pack,
    required int id,
    required bool Function(String code) taken,
  }) {
    final body = id.toString().padLeft(10, '0');
    for (var type = pack ? 1 : 0; type <= 9; type += 2) {
      final twelve = '2$type$body';
      final code = '$twelve${checkDigit(twelve)}';
      if (!taken(code)) return code;
    }
    // Los 5 números del artículo ocupados a mano: improbable; se devuelve
    // el primero y la validación de repetidos avisará
    final twelve = '2${pack ? 1 : 0}$body';
    return '$twelve${checkDigit(twelve)}';
  }
}
