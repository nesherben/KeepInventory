import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/label_sheet.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';

// EXP-013: pegatinas, reparto en hojas
void main() {
  final taza = Product(
    id: 1,
    name: 'Taza azul',
    units: 7,
    price: 8,
    cost: 3,
    barcode: '4006381333931',
  );
  final agotado = Product(id: 2, name: 'Agotado', units: 0, price: 5, cost: 2);
  final regalo = Pack(
    id: 3,
    name: 'Pack regalo',
    price: 20,
    units: 2,
    items: const [],
  );

  test('según stock y una de cada', () {
    expect(LabelSheet.byStock([taza, agotado], [regalo]), {
      'p:1': 7,
      'p:2': 0,
      'k:3': 2,
    });
    expect(LabelSheet.oneEach([taza], [regalo]), {'p:1': 1, 'k:3': 1});
    // Un servicio no tiene unidades que contar
    final grabado = Product(
      id: 9,
      name: 'Grabado',
      units: 0,
      price: 5,
      cost: 1,
      isService: true,
    );
    expect(LabelSheet.byStock([grabado], const []), {'p:9': 0});
    expect(LabelSheet.oneEach([grabado], const []), {'p:9': 1});
  });

  test('items usa el código propio o el interno', () {
    final items = LabelSheet.items(
      {'p:1': 2, 'p:2': 0, 'k:3': 1},
      products: [taza, agotado],
      packs: [regalo],
    );
    expect(items.map((i) => i.code), ['4006381333931', 'PK-3']);
    expect(LabelSheet.total(items), 3);
  });

  test('items van por nombre: productos y luego packs', () {
    final items = LabelSheet.items(
      {'p:1': 1, 'p:2': 1, 'k:3': 1},
      products: [taza, agotado],
      packs: [regalo],
    );
    expect(items.map((i) => i.name), ['Agotado', 'Taza azul', 'Pack regalo']);
  });

  test('40 pegatinas en hoja 3×8 son 2 hojas', () {
    final pages = LabelSheet.pages([
      const LabelItem(name: 'A', price: 1, code: 'X', count: 40),
    ], LabelPaper.a4x24);
    expect(pages, hasLength(2));
    expect(pages.first, hasLength(24));
    expect(pages.last, hasLength(16));
  });

  test('empezar en la etiqueta 5 deja 4 huecos', () {
    final slots = LabelSheet.slots(
      [const LabelItem(name: 'A', price: 1, code: 'X', count: 2)],
      LabelPaper.a4x24,
      start: 5,
    );
    expect(slots.take(4), everyElement(isNull));
    expect(slots, hasLength(6));
  });

  test('en rollo, una por página y sin huecos', () {
    final pages = LabelSheet.pages(
      [const LabelItem(name: 'A', price: 1, code: 'X', count: 3)],
      LabelPaper.roll50x30,
      start: 5,
    );
    expect(pages, hasLength(3));
    expect(pages.every((p) => p.length == 1 && p.first != null), isTrue);
  });

  test('simbología según el código', () {
    expect(LabelSymbology.of('4006381333931'), LabelSymbology.ean13);
    expect(LabelSymbology.of('036000291452'), LabelSymbology.upcA);
    expect(LabelSymbology.of('4006381333932'), LabelSymbology.code128);
    expect(LabelSymbology.of('ABC-1'), LabelSymbology.code128);
  });

  test('countOf y hasContent', () {
    expect(LabelSheet.countOf({'p:1': 3, 'p:2': 0, 'k:3': 2}), (2, 5));
    const none = ExportOptions(mode: ExportMode.labels);
    expect(none.hasContent, isFalse);
    expect(none.needsSales, isFalse);
    expect(none.copyWith(labelCounts: {'p:1': 1}).hasContent, isTrue);
  });
}
