import '../../inventory/domain/barcode_generator.dart';
import '../../inventory/domain/product.dart';
import '../../packs/domain/pack.dart';

/// Artículo encontrado por su código: un producto o un pack.
class BarcodeMatch {
  final Product? product;
  final Pack? pack;

  const BarcodeMatch.product(Product this.product) : pack = null;
  const BarcodeMatch.pack(Pack this.pack) : product = null;

  String get name => product?.name ?? pack!.name;
}

/// Busca productos y packs por código (INV-015, SALES-025). Primero el código
/// guardado y, si no, el interno (`P-12`, `PK-3`). Solo recibe artículos
/// activos: quien llama ya los tiene filtrados.
class BarcodeLookup {
  final List<Product> products;
  final List<Pack> packs;

  BarcodeLookup({required this.products, required this.packs});

  late final Map<String, BarcodeMatch> _byCode = {
    for (final p in packs)
      if (ItemBarcode.normalize(p.barcode) case final c?)
        ItemBarcode.key(c): BarcodeMatch.pack(p),
    // Los productos después: ante un repetido antiguo gana el producto
    for (final p in products)
      if (ItemBarcode.normalize(p.barcode) case final c?)
        ItemBarcode.key(c): BarcodeMatch.product(p),
  };

  static final _internal = RegExp(r'^(PK|P)-(\d+)$');

  /// El artículo con el código [raw], o null si ninguno lo tiene.
  BarcodeMatch? find(String raw) {
    final code = ItemBarcode.normalize(raw);
    if (code == null) return null;
    final saved = _byCode[ItemBarcode.key(code)];
    if (saved != null) return saved;
    final m = _internal.firstMatch(code.toUpperCase());
    if (m == null) return null;
    final id = int.parse(m.group(2)!);
    if (m.group(1) == 'PK') {
      for (final p in packs) {
        if (p.id == id) return BarcodeMatch.pack(p);
      }
    } else {
      for (final p in products) {
        if (p.id == id) return BarcodeMatch.product(p);
      }
    }
    return null;
  }

  /// Nombre del otro artículo que ya usa [raw], o null si está libre. Ignora
  /// el propio artículo ([productId] o [packId]).
  String? usedBy(String raw, {int? productId, int? packId}) {
    final code = ItemBarcode.normalize(raw);
    if (code == null) return null;
    final key = ItemBarcode.key(code);
    for (final p in products) {
      if (p.id == productId) continue;
      final c = ItemBarcode.normalize(p.barcode);
      if (c != null && ItemBarcode.key(c) == key) return p.name;
    }
    for (final p in packs) {
      if (p.id == packId) continue;
      final c = ItemBarcode.normalize(p.barcode);
      if (c != null && ItemBarcode.key(c) == key) return p.name;
    }
    return null;
  }

  /// ¿Algún artículo tiene ya este código? (para generar uno libre)
  bool isTaken(String code) => usedBy(code) != null;

  /// EAN-13 interno libre para un artículo (INV-015). Sin [id] (alta nueva)
  /// usa el siguiente al mayor id conocido; la comprobación de repetidos
  /// garantiza que no choque con otro.
  String generate({required bool pack, int? id}) {
    var base = id;
    if (base == null) {
      final ids = pack
          ? packs.map((p) => p.id ?? 0)
          : products.map((p) => p.id ?? 0);
      base = ids.fold<int>(0, (a, b) => a > b ? a : b) + 1;
    }
    return ItemBarcode.generate(pack: pack, id: base, taken: isTaken);
  }
}

/// Ignora la misma lectura repetida en menos de [gap] (SALES-025): la cámara
/// lee el mismo código varias veces seguidas mientras se apunta.
class RepeatGuard {
  RepeatGuard({this.gap = const Duration(milliseconds: 1500)});

  final Duration gap;
  String? _last;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// true si la lectura cuenta.
  bool accept(String code, DateTime at) {
    if (code == _last && at.difference(_lastAt) < gap) return false;
    _last = code;
    _lastAt = at;
    return true;
  }
}
