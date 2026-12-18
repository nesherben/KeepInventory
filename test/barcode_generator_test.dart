import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/domain/barcode_generator.dart';

// INV-015: códigos de barras de productos y packs
void main() {
  test('normalize recorta y vacío es sin código', () {
    expect(ItemBarcode.normalize('  123 '), '123');
    expect(ItemBarcode.normalize('   '), isNull);
    expect(ItemBarcode.normalize(null), isNull);
  });

  test('reconoce EAN-13 y UPC-A por su dígito de control', () {
    expect(ItemBarcode.isEan13('4006381333931'), isTrue);
    expect(ItemBarcode.isEan13('4006381333932'), isFalse);
    expect(ItemBarcode.isUpcA('036000291452'), isTrue);
    expect(ItemBarcode.isUpcA('036000291453'), isFalse);
    expect(ItemBarcode.isEan13('ABC'), isFalse);
  });

  test('UPC-A y su EAN-13 con 0 delante comparten clave', () {
    expect(ItemBarcode.key('036000291452'), ItemBarcode.key('0036000291452'));
    expect(ItemBarcode.key(' abc-1 '), 'ABC-1');
  });

  test('genera un EAN-13 interno que empieza por 2', () {
    final code = ItemBarcode.generate(pack: false, id: 12, taken: (_) => false);
    expect(code, hasLength(13));
    expect(code.startsWith('20'), isTrue);
    expect(code.substring(2, 12), '0000000012');
    expect(ItemBarcode.isEan13(code), isTrue);
  });

  test('producto y pack con el mismo id dan códigos distintos', () {
    final p = ItemBarcode.generate(pack: false, id: 3, taken: (_) => false);
    final k = ItemBarcode.generate(pack: true, id: 3, taken: (_) => false);
    expect(p, isNot(k));
    expect(k.startsWith('21'), isTrue);
  });

  test('si el código ya está usado busca el siguiente libre', () {
    final first = ItemBarcode.generate(pack: false, id: 7, taken: (_) => false);
    final next = ItemBarcode.generate(
      pack: false,
      id: 7,
      taken: (c) => c == first,
    );
    expect(next, isNot(first));
    expect(next.startsWith('22'), isTrue);
    expect(ItemBarcode.isEan13(next), isTrue);
  });
}
