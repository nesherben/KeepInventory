import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/sales/domain/barcode_lookup.dart';

// INV-015 / SALES-025: buscar artículos por su código
void main() {
  final taza = Product(
    id: 12,
    name: 'Taza azul',
    units: 5,
    price: 8,
    cost: 3,
    barcode: '036000291452',
  );
  final libreta = Product(id: 4, name: 'Libreta', units: 2, price: 5, cost: 2);
  final regalo = Pack(
    id: 3,
    name: 'Pack regalo',
    price: 20,
    items: const [],
    barcode: 'ABC-99',
  );
  final caja = Pack(id: 8, name: 'Caja', price: 10, items: const []);
  final lookup = BarcodeLookup(
    products: [taza, libreta],
    packs: [regalo, caja],
  );

  test('encuentra por el código guardado, sin mayúsculas ni espacios', () {
    expect(lookup.find(' abc-99 ')?.pack, regalo);
    expect(lookup.find('036000291452')?.product, taza);
  });

  test('UPC-A leído como EAN-13 con 0 delante', () {
    expect(lookup.find('0036000291452')?.product, taza);
  });

  test('código interno P- y PK-', () {
    expect(lookup.find('P-4')?.product, libreta);
    expect(lookup.find('pk-8')?.pack, caja);
    expect(lookup.find('P-99'), isNull);
  });

  test('código desconocido o vacío', () {
    expect(lookup.find('999'), isNull);
    expect(lookup.find('  '), isNull);
  });

  test('usedBy dice quién usa el código, sin contar el propio', () {
    expect(lookup.usedBy('abc-99'), 'Pack regalo');
    expect(lookup.usedBy('ABC-99', packId: 3), isNull);
    expect(lookup.usedBy('0036000291452', packId: 3), 'Taza azul');
    expect(lookup.usedBy('036000291452', productId: 12), isNull);
    expect(lookup.usedBy('nuevo'), isNull);
    expect(lookup.isTaken('ABC-99'), isTrue);
  });

  test('generate da un EAN-13 libre; sin id usa el siguiente', () {
    final forTaza = lookup.generate(pack: false, id: 12);
    expect(forTaza.substring(2, 12), '0000000012');
    final fresh = lookup.generate(pack: false);
    expect(fresh.substring(2, 12), '0000000013');
    final freshPack = lookup.generate(pack: true);
    expect(freshPack.startsWith('21'), isTrue);
    expect(freshPack.substring(2, 12), '0000000009');
  });

  test('RepeatGuard ignora la misma lectura en menos de 1,5 s', () {
    final guard = RepeatGuard();
    final t0 = DateTime(2026, 12, 18, 10);
    expect(guard.accept('A', t0), isTrue);
    expect(guard.accept('A', t0.add(const Duration(seconds: 1))), isFalse);
    expect(guard.accept('B', t0.add(const Duration(seconds: 1))), isTrue);
    expect(guard.accept('B', t0.add(const Duration(seconds: 3))), isTrue);
  });
}
