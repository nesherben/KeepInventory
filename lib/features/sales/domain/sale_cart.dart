import 'dart:collection';

import '../../inventory/domain/product.dart';
import '../../packs/domain/pack.dart';
import '../../promotions/domain/combo.dart';
import '../../promotions/domain/promotion.dart';
import 'manual_line_discount.dart';
import 'sale_cart_pricing_calculator.dart';

/// Qué pasó al cambiar el carrito, para que la pantalla avise.
class CartChange {
  const CartChange({
    required this.applied,
    this.lastUnit = false,
    this.agreedTotalDropped = false,
    this.droppedDiscounts = const [],
  });

  /// No cambió nada: sin stock al añadir, o no estaba al quitar.
  static const none = CartChange(applied: false);

  final bool applied;

  /// La unidad añadida es la última que queda.
  final bool lastUnit;

  /// Había un total acordado y se ha quitado: era para otro carrito.
  final bool agreedTotalDropped;

  /// Productos que pierden su descuento manual porque ahora manda su
  /// promoción o un combo.
  final List<Product> droppedDiscounts;
}

/// Carrito de la caja: qué hay dentro, sus descuentos y cuánto suma.
///
/// Reúne las reglas que tienen que cumplirse a la vez (SALES-002, 004, 013 y
/// 014): nunca más unidades que stock (los servicios no tienen), el total acordado y los descuentos de
/// línea no conviven, y el total acordado no sobrevive a un cambio de
/// contenido. El precio se calcula una vez por cambio, no en cada lectura.
class SaleCart {
  final Map<Product, int> _products = {};
  final Map<Pack, int> _packs = {};
  final Map<int, ManualLineDiscount> _lineDiscounts = {};
  double _adjustmentFactor = 1.0;

  Map<int, Promotion> _promotions = const {};
  List<Combo> _combos = const [];

  CartPricing? _pricing;
  CartPricing? _basePricing;

  /// Vistas de solo lectura: el carrito solo cambia con sus métodos.
  late final Map<Product, int> products = UnmodifiableMapView(_products);
  late final Map<Pack, int> packs = UnmodifiableMapView(_packs);

  /// Descuentos manuales por id de producto.
  late final Map<int, ManualLineDiscount> lineDiscounts = UnmodifiableMapView(
    _lineDiscounts,
  );

  /// Total acordado / total sin descuentos (1 = sin total acordado).
  double get adjustmentFactor => _adjustmentFactor;

  bool get isEmpty => _products.isEmpty && _packs.isEmpty;
  bool get isNotEmpty => !isEmpty;
  bool get hasAdjustment => (_adjustmentFactor - 1).abs() > 0.0000001;

  int get itemCount =>
      SaleCartPricingCalculator.countItems(products: _products, packs: _packs);

  /// Precio con ofertas, combos y descuentos de línea.
  CartPricing get pricing => _pricing ??= _price(_lineDiscounts);

  /// Total SIN descuentos de línea: la base del total acordado.
  double get baseTotal => (_basePricing ??= _price(const {})).total;

  /// Lo que se cobra.
  double get total => pricing.total * _adjustmentFactor;

  CartPricing _price(Map<int, ManualLineDiscount> discounts) =>
      SaleCartPricingCalculator.price(
        products: _products,
        packs: _packs,
        promotions: _promotions,
        combos: _combos,
        lineDiscounts: discounts,
      );

  void _changed() {
    _pricing = null;
    _basePricing = null;
  }

  // ------------------------------------------------------------------
  // Contenido
  // ------------------------------------------------------------------

  CartChange addProduct(Product product) =>
      _add(_products, product, stock: product.stockLimit);

  CartChange addPack(Pack pack) => _add(_packs, pack, stock: pack.units);

  /// Quita una unidad, o la línea entera con [all].
  CartChange removeProduct(Product product, {bool all = false}) =>
      _remove(_products, product, all: all);

  CartChange removePack(Pack pack, {bool all = false}) =>
      _remove(_packs, pack, all: all);

  /// [stock] null = sin límite (servicios, SALES-030).
  CartChange _add<T>(Map<T, int> lines, T item, {required int? stock}) {
    final quantity = lines[item] ?? 0;
    if (stock != null && quantity >= stock) return CartChange.none;
    lines[item] = quantity + 1;
    return _contentChanged(lastUnit: quantity + 1 == stock);
  }

  CartChange _remove<T>(Map<T, int> lines, T item, {required bool all}) {
    final quantity = lines[item];
    if (quantity == null) return CartChange.none;
    if (all || quantity <= 1) {
      lines.remove(item);
      if (item is Product) _lineDiscounts.remove(item.id);
    } else {
      lines[item] = quantity - 1;
    }
    return _contentChanged();
  }

  CartChange _contentChanged({bool lastUnit = false}) {
    _changed();
    // Con el carrito vacío no hay nada que avisar: solo se empieza de cero
    final agreedTotalDropped = hasAdjustment && isNotEmpty;
    _adjustmentFactor = 1.0;
    return CartChange(
      applied: true,
      lastUnit: lastUnit,
      agreedTotalDropped: agreedTotalDropped,
      droppedDiscounts: _pruneLineDiscounts(),
    );
  }

  /// Quita los descuentos manuales de líneas que ahora cubre del todo su
  /// promoción o un combo (manda la oferta) y dice cuáles eran.
  List<Product> _pruneLineDiscounts() {
    if (_lineDiscounts.isEmpty) return const [];
    final dropped = SaleCartPricingCalculator.lineDiscountsToDrop(
      products: _products,
      packs: _packs,
      promotions: _promotions,
      combos: _combos,
      discountedIds: _lineDiscounts.keys.toSet(),
    );
    if (dropped.isEmpty) return const [];
    for (final product in dropped) {
      _lineDiscounts.remove(product.id);
    }
    _changed();
    return dropped;
  }

  void clear() {
    _products.clear();
    _packs.clear();
    _lineDiscounts.clear();
    _adjustmentFactor = 1.0;
    _changed();
  }

  // ------------------------------------------------------------------
  // Descuentos
  // ------------------------------------------------------------------

  /// Fija el total acordado y quita los descuentos de línea. No hace nada si
  /// el carrito no vale nada.
  void setAgreedTotal(double agreedTotal) {
    final base = baseTotal;
    if (base <= 0) return;
    _lineDiscounts.clear();
    _adjustmentFactor = agreedTotal / base;
    _changed();
  }

  void clearAgreedTotal() => _adjustmentFactor = 1.0;

  /// Descuento manual de una línea (null = quitarlo). Ponerlo quita el total
  /// acordado.
  void setLineDiscount(int productId, ManualLineDiscount? discount) {
    if (discount == null) {
      _lineDiscounts.remove(productId);
    } else {
      _adjustmentFactor = 1.0;
      _lineDiscounts[productId] = discount;
    }
    _changed();
  }

  // ------------------------------------------------------------------
  // Catálogo recargado
  // ------------------------------------------------------------------

  /// Cantidades por id, para guardarlas o pasarlas a un catálogo nuevo.
  Map<int, int> get productQuantities => {
    for (final e in _products.entries) ?e.key.id: e.value,
  };

  Map<int, int> get packQuantities => {
    for (final e in _packs.entries) ?e.key.id: e.value,
  };

  /// Apunta el carrito al catálogo recién cargado. Las cantidades se recortan
  /// al stock actual y lo que ya no existe se descarta; en ese caso el total
  /// acordado deja de valer.
  ///
  /// Sin [productQuantities] se parte de lo que ya hay; con ellas se recupera
  /// un carrito guardado, con sus descuentos.
  void loadCatalog({
    required List<Product> products,
    required List<Pack> packs,
    required Map<int, Promotion> promotions,
    required List<Combo> combos,
    Map<int, int>? productQuantities,
    Map<int, int>? packQuantities,
    Map<int, ManualLineDiscount>? lineDiscounts,
    double? adjustmentFactor,
  }) {
    final wantedProducts = productQuantities ?? this.productQuantities;
    final wantedPacks = packQuantities ?? this.packQuantities;
    if (lineDiscounts != null) {
      final restored = Map.of(lineDiscounts);
      _lineDiscounts
        ..clear()
        ..addAll(restored);
    }
    if (adjustmentFactor != null) _adjustmentFactor = adjustmentFactor;
    _promotions = promotions;
    _combos = combos;

    var clamped = false;
    void refill<T>(
      Map<T, int> lines,
      Map<int, int> wanted,
      Iterable<({int? id, T item, int? stock})> catalog,
    ) {
      lines.clear();
      for (final entry in catalog) {
        final quantity = wanted[entry.id];
        if (quantity == null) continue;
        final stock = entry.stock;
        final kept = stock == null || quantity < stock ? quantity : stock;
        if (kept != quantity) clamped = true;
        if (kept > 0) lines[entry.item] = kept;
      }
    }

    refill(_products, wantedProducts, [
      for (final p in products) (id: p.id, item: p, stock: p.stockLimit),
    ]);
    refill(_packs, wantedPacks, [
      for (final p in packs) (id: p.id, item: p, stock: p.units),
    ]);

    final present = {for (final p in _products.keys) p.id};
    _lineDiscounts.removeWhere((id, _) => !present.contains(id));
    final gone =
        _products.length + _packs.length <
        wantedProducts.length + wantedPacks.length;
    if (clamped || gone || isEmpty) _adjustmentFactor = 1.0;
    _changed();
  }
}
