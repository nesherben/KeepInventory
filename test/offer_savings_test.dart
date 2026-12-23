import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/promotions/domain/promotion.dart';
import 'package:keepinventory/features/promotions/presentation/promotion_label.dart';
import 'package:keepinventory/features/sales/domain/offer_savings.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// PROMO-012: lo que se deja de ganar con cada oferta
void main() {
  SaleItem item({
    int quantity = 1,
    required double price,
    double original = 5,
    int? combo,
    Promotion? now,
    double? promo = 12,
    ManualDiscountType? manual,
    double? manualValue,
  }) => SaleItem(
    productId: 1,
    quantity: quantity,
    historicalPrice: price,
    originalPrice: original,
    saleComboId: combo,
    promotionId: 1,
    promoType: 'bundle_fixed_price',
    promoThreshold: 3,
    promoDiscount: promo,
    currentPromotion: now,
    manualDiscountType: manual,
    manualDiscountValue: manualValue,
  );
  Sale sale(
    List<SaleItem> items, {
    String? fair,
    int day = 1,
    double factor = 1,
    List<SaleCombo> combos = const [],
  }) => Sale(
    date: DateTime(2026, 12, day, 10),
    totalAmount: 0,
    fairName: fair,
    items: items,
    adjustmentFactor: factor,
    combos: combos,
  );
  SaleCombo combo(String name) =>
      SaleCombo(id: 7, name: name, price: 15, quantity: 1, slots: const []);
  String byName(SaleItem i) => i.currentPromotion?.name ?? 'borrada';

  test('promoción y combo suman frente al precio suelto', () {
    final offers = OfferSavings.from([
      sale([item(quantity: 3, price: 4)]),
      // El total acordado no cuenta como oferta
      sale([item(quantity: 3, price: 4)], factor: 0.5),
      sale(
        [item(price: 8, original: 10, combo: 7)],
        combos: [combo('Desayuno')],
      ),
    ], byName);
    expect(
      [for (final o in offers) (o.name, o.isCombo)],
      [('borrada', false), ('Desayuno', true)],
    );
    expect(offers.first.amount, closeTo(6, 1e-9));
    expect(offers.last.amount, closeTo(2, 1e-9));
  });

  test('sin llegar a la cantidad mínima no aparece', () {
    expect(
      OfferSavings.from([
        sale([item(quantity: 2, price: 5)]),
      ], byName),
      isEmpty,
    );
  });

  test('lo rebajado a mano no es de la oferta, ni su céntimo', () {
    // 10 % de 9,99 € cobrado a 8,99 €: el redondeo no crea una oferta
    final line = item(
      price: 8.99,
      original: 9.99,
      manual: ManualDiscountType.percent,
      manualValue: 10,
    );
    expect(OfferSavings.ofLine(line).offer, 0);
    expect(OfferSavings.ofLine(line).manual, closeTo(1, 1e-9));
  });

  test('por feria o día, con las claves del balance', () {
    final groups = OfferSavings.byGroup([
      sale([item(quantity: 3, price: 4)], fair: 'Mercado'),
      sale([item(quantity: 3, price: 4)], fair: 'Mercado', day: 2),
      sale([item(quantity: 3, price: 4)], day: 3),
    ], byName);
    expect(groups.keys, ['Mercado', '2026-12-03']);
    expect(groups['Mercado']!.single.amount, closeTo(6, 1e-9));
  });

  test(
    'nombre: el actual, y si se borró o era automático, lo vendido',
    () async {
      final l = await AppLocalizations.delegate.load(const Locale('es'));
      Promotion promo(String name, double value) => Promotion(
        id: 1,
        name: name,
        type: 'bundle_fixed_price',
        threshold: 3,
        discountValue: value,
      );
      String label(SaleItem i) => soldPromotionLabel(l, 'es', i);

      final sold = label(item(price: 4));
      expect(sold, startsWith('3 por 12'));
      expect(label(item(price: 4, now: promo('Navidad', 10))), 'Navidad');
      // Nombre automático y condiciones cambiadas: valen las de la venta
      final auto = promotionAutoName(
        l,
        'es',
        type: 'bundle_fixed_price',
        threshold: 3,
        value: 10,
      );
      expect(label(item(price: 4, now: promo(auto, 10))), sold);
      // Ticket antiguo sin condiciones guardadas
      expect(label(item(price: 4, promo: null)), l.offerUnknown);
    },
  );
}
