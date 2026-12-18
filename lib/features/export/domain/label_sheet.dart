import '../../inventory/domain/barcode_generator.dart';
import '../../inventory/domain/inventory_view.dart';
import '../../inventory/domain/product.dart';
import '../../packs/domain/pack.dart';

/// Papel de las pegatinas (EXP-013): hojas A4 de etiquetas o rollo térmico.
enum LabelPaper {
  /// A4 de 3×8 etiquetas de 70×37 mm (24 por hoja).
  a4x24(70, 37, cols: 3, rows: 8),

  /// A4 de 4×10 etiquetas de 52,5×29,7 mm (40 por hoja).
  a4x40(52.5, 29.7, cols: 4, rows: 10),

  /// A4 de 5×13 etiquetas de 38×21,2 mm (65 por hoja).
  a4x65(38, 21.2, cols: 5, rows: 13),

  /// Rollo de etiquetas térmicas, una por página.
  roll40x30(40, 30),
  roll50x30(50, 30),
  roll58x40(58, 40);

  const LabelPaper(this.widthMm, this.heightMm, {this.cols, this.rows});

  final double widthMm;
  final double heightMm;

  /// Columnas y filas de la hoja; null en rollo.
  final int? cols;
  final int? rows;

  bool get isSheet => cols != null;

  /// Etiquetas por página (1 en rollo).
  int get perPage => isSheet ? cols! * rows! : 1;

  static const sheets = [a4x24, a4x40, a4x65];
  static const rolls = [roll40x30, roll50x30, roll58x40];
}

/// Qué código lleva la pegatina.
enum LabelCode { barcode, qr }

/// Simbología de barras según el código (EAN-13/UPC-A si lo es; si no, 128).
enum LabelSymbology {
  ean13,
  upcA,
  code128;

  static LabelSymbology of(String code) {
    if (ItemBarcode.isEan13(code)) return ean13;
    if (ItemBarcode.isUpcA(code)) return upcA;
    return code128;
  }
}

/// Clave de un artículo en la selección: `p:12` (producto) o `k:3` (pack).
String labelKeyOfProduct(int id) => 'p:$id';
String labelKeyOfPack(int id) => 'k:$id';

/// Una pegatina que se imprime (el artículo ya con su código).
class LabelItem {
  const LabelItem({
    required this.name,
    required this.price,
    required this.code,
    this.count = 1,
  });
  final String name;
  final double price;
  final String code;
  final int count;
}

/// Reparto de las pegatinas en páginas. Lógica pura.
abstract final class LabelSheet {
  /// Las etiquetas en orden, una por unidad. En hoja A4, las [start] − 1
  /// primeras posiciones quedan en blanco (null) para aprovechar hojas usadas.
  static List<LabelItem?> slots(
    List<LabelItem> items,
    LabelPaper paper, {
    int start = 1,
  }) {
    final blanks = paper.isSheet ? (start - 1).clamp(0, paper.perPage - 1) : 0;
    return [
      for (var i = 0; i < blanks; i++) null,
      for (final item in items)
        for (var i = 0; i < item.count; i++) item,
    ];
  }

  /// Las [slots] partidas en páginas.
  static List<List<LabelItem?>> pages(
    List<LabelItem> items,
    LabelPaper paper, {
    int start = 1,
  }) {
    final all = slots(items, paper, start: start);
    final size = paper.perPage;
    return [
      for (var i = 0; i < all.length; i += size)
        all.sublist(i, (i + size).clamp(0, all.length)),
    ];
  }

  /// Nº de pegatinas (sin los huecos en blanco).
  static int total(Iterable<LabelItem> items) =>
      items.fold(0, (sum, i) => sum + i.count);

  /// Las pegatinas elegidas en [counts] (claves `p:`/`k:`), en el orden de
  /// [products] y luego [packs]. Sin código propio (no debería: se genera al
  /// exportar) se usa el interno.
  static List<LabelItem> items(
    Map<String, int> counts, {
    required List<Product> products,
    required List<Pack> packs,
  }) => [
    for (final p in _byName(products, (p) => p.name))
      if ((counts[labelKeyOfProduct(p.id ?? 0)] ?? 0) > 0)
        LabelItem(
          name: p.name,
          price: p.price,
          code: ItemBarcode.normalize(p.barcode) ?? 'P-${p.id}',
          count: counts[labelKeyOfProduct(p.id ?? 0)]!,
        ),
    for (final k in _byName(packs, (k) => k.name))
      if ((counts[labelKeyOfPack(k.id ?? 0)] ?? 0) > 0)
        LabelItem(
          name: k.name,
          price: k.price,
          code: ItemBarcode.normalize(k.barcode) ?? 'PK-${k.id}',
          count: counts[labelKeyOfPack(k.id ?? 0)]!,
        ),
  ];

  /// Copia ordenada por nombre, como en el inventario.
  static List<T> _byName<T>(List<T> list, String Function(T) name) =>
      [...list]..sort((a, b) => InventoryView.compareNames(name(a), name(b)));

  /// «Según stock»: una por unidad (los packs, por unidades montadas).
  static Map<String, int> byStock(List<Product> products, List<Pack> packs) => {
    for (final p in products)
      if (p.id != null) labelKeyOfProduct(p.id!): p.units < 0 ? 0 : p.units,
    for (final k in packs)
      if (k.id != null) labelKeyOfPack(k.id!): k.units < 0 ? 0 : k.units,
  };

  /// «Una de cada».
  static Map<String, int> oneEach(List<Product> products, List<Pack> packs) => {
    for (final p in products)
      if (p.id != null) labelKeyOfProduct(p.id!): 1,
    for (final k in packs)
      if (k.id != null) labelKeyOfPack(k.id!): 1,
  };

  /// Artículos con alguna pegatina y nº total de pegatinas.
  static (int items, int labels) countOf(Map<String, int> counts) {
    var items = 0;
    var labels = 0;
    for (final c in counts.values) {
      if (c <= 0) continue;
      items++;
      labels += c;
    }
    return (items, labels);
  }
}
