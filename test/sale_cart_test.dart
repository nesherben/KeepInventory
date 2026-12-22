import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/promotions/domain/promotion.dart';
import 'package:keepinventory/features/sales/domain/manual_line_discount.dart';
import 'package:keepinventory/features/sales/domain/sale_cart.dart';

void main() {
  Product product(int id, {int units = 10, double price = 10, int? promo}) =>
      Product(
        id: id,
        name: 'P$id',
        units: units,
        price: price,
        cost: 1,
        promotionId: promo,
      );
  final pack = Pack(id: 1, name: 'Pack', price: 25, units: 1, items: []);
  const tenPercent = ManualLineDiscount.percent(10);
  final threeFor20 = Promotion(
    id: 7,
    name: '3 por 20',
    type: 'bundle_fixed_price',
    threshold: 3,
    discountValue: 20,
  );

  SaleCart cartWith(List<Product> products, {List<Pack> packs = const []}) =>
      SaleCart()..loadCatalog(
        products: products,
        packs: packs,
        promotions: {7: threeFor20},
        combos: const [],
      );

  test('never holds more units than the stock', () {
    final p = product(1, units: 2);
    final cart = cartWith([p], packs: [pack]);
    expect(cart.addProduct(p).lastUnit, isFalse);
    expect(cart.addProduct(p).lastUnit, isTrue);
    expect(cart.addProduct(p).applied, isFalse);
    expect(cart.addPack(pack).applied, isTrue);
    expect(cart.addPack(pack).applied, isFalse);
    expect(cart.itemCount, 3);
    expect(cart.total, 45);
  });

  test('the total follows every change', () {
    final p = product(1);
    final cart = cartWith([p]);
    cart.addProduct(p);
    expect(cart.total, 10);
    cart.addProduct(p);
    expect(cart.total, 20);
    cart.removeProduct(p);
    expect(cart.total, 10);
    cart.setLineDiscount(1, tenPercent);
    expect(cart.total, 9);
    expect(cart.baseTotal, 10);
    cart.setLineDiscount(1, null);
    expect(cart.total, 10);
    cart.clear();
    expect(cart.total, 0);
    expect(cart.isEmpty, isTrue);
  });

  test('an agreed total and line discounts never live together', () {
    final p = product(1);
    final cart = cartWith([p])..addProduct(p);
    cart.setLineDiscount(1, tenPercent);
    cart.setAgreedTotal(8);
    expect(cart.lineDiscounts, isEmpty);
    expect(cart.total, 8);
    cart.setLineDiscount(1, tenPercent);
    expect(cart.hasAdjustment, isFalse);
    expect(cart.total, 9);
  });

  test('changing the content drops the agreed total and says so', () {
    final p = product(1);
    final cart = cartWith([p])..addProduct(p);
    cart.setAgreedTotal(8);
    expect(cart.addProduct(p).agreedTotalDropped, isTrue);
    expect(cart.total, 20);
    expect(cart.addProduct(p).agreedTotalDropped, isFalse);
  });

  test('emptying the cart resets the agreed total without a warning', () {
    final p = product(1);
    final cart = cartWith([p])..addProduct(p);
    cart.setAgreedTotal(8);
    expect(cart.removeProduct(p).agreedTotalDropped, isFalse);
    expect(cart.hasAdjustment, isFalse);
  });

  test('a promotion that covers the whole line drops its discount', () {
    final p = product(1, promo: 7);
    final cart = cartWith([p])
      ..addProduct(p)
      ..addProduct(p);
    cart.setLineDiscount(1, tenPercent);
    expect(cart.total, 18);
    expect(cart.addProduct(p).droppedDiscounts, [p]);
    expect(cart.lineDiscounts, isEmpty);
    expect(cart.total, 20);
  });

  test('removing a line removes its discount; an absent one is a no-op', () {
    final p = product(1);
    final cart = cartWith([p])
      ..addProduct(p)
      ..addProduct(p);
    cart.setLineDiscount(1, tenPercent);
    expect(cart.removeProduct(p, all: true).applied, isTrue);
    expect(cart.lineDiscounts, isEmpty);
    expect(cart.removeProduct(p).applied, isFalse);
    expect(cart.removePack(pack).applied, isFalse);
  });

  group('reloading the catalogue', () {
    test('keeps the cart and points it at the new objects', () {
      final p = product(1);
      final cart = cartWith([p])..addProduct(p);
      cart.setAgreedTotal(8);
      final fresh = product(1, price: 12);
      cart.loadCatalog(
        products: [fresh],
        packs: const [],
        promotions: const {},
        combos: const [],
      );
      expect(cart.products.keys.single, same(fresh));
      // Mismo contenido: el total acordado sigue
      expect(cart.hasAdjustment, isTrue);
    });

    test('clamps to the new stock and forgets the agreed total', () {
      final p = product(1);
      final cart = cartWith([p]);
      for (var i = 0; i < 5; i++) {
        cart.addProduct(p);
      }
      cart.setAgreedTotal(40);
      cart.loadCatalog(
        products: [product(1, units: 3)],
        packs: const [],
        promotions: const {},
        combos: const [],
      );
      expect(cart.itemCount, 3);
      expect(cart.total, 30);
    });

    test('an item that no longer exists also drops the agreed total', () {
      final a = product(1);
      final b = product(2);
      final cart = cartWith([a, b])
        ..addProduct(a)
        ..addProduct(b);
      cart.setAgreedTotal(10);
      cart.loadCatalog(
        products: [product(1)],
        packs: const [],
        promotions: const {},
        combos: const [],
      );
      expect(cart.total, 10);
      expect(cart.hasAdjustment, isFalse);
    });

    test('restores a saved session with its discounts', () {
      final cart = SaleCart()
        ..loadCatalog(
          products: [product(1), product(2)],
          packs: [pack],
          promotions: const {},
          combos: const [],
          productQuantities: {1: 2, 99: 1},
          packQuantities: {1: 1},
          lineDiscounts: {1: tenPercent, 99: tenPercent},
          adjustmentFactor: 1,
        );
      expect(cart.productQuantities, {1: 2});
      expect(cart.packQuantities, {1: 1});
      expect(cart.lineDiscounts.keys, [1]);
      expect(cart.total, 18 + 25);
    });
  });
}
