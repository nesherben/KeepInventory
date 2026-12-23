import 'dart:math' as math;

import 'sale.dart';

/// Lo que dejó de ganar una promoción o un combo: lo que habrían costado sus
/// unidades sueltas menos lo que se cobró por ellas (PROMO-012).
class OfferSaving {
  const OfferSaving(this.name, this.amount, {this.isCombo = false});

  final String name;
  final double amount;
  final bool isCombo;
}

/// Cálculo único de lo rebajado con ofertas, con los precios guardados en la
/// venta: Inicio, balance, informe y tickets dan así la misma cifra.
class OfferSavings {
  const OfferSavings._();

  /// Rebaja de una línea (sin el ajuste del total acordado), separada en lo
  /// que es de la oferta y lo que se descontó a mano.
  static ({double offer, double manual}) ofLine(SaleItem i) {
    final paid = i.historicalPrice * i.quantity;
    final off = math.max(0.0, i.refundUnitPrice * i.quantity - paid);
    var manual = 0.0;
    if (i.hasManualDiscount) {
      final value = i.manualDiscountValue!;
      manual = i.manualDiscountType == ManualDiscountType.amount
          ? value
          : (value >= 100 ? off : paid * value / (100 - value));
      manual = math.min(manual, off);
      // El céntimo del redondeo es del descuento a mano, no de una oferta
      if (off - manual < 0.011) manual = off;
    }
    return (offer: off - manual, manual: manual);
  }

  /// Una fila por promoción y por combo, de más a menos. [promotionName] da
  /// el nombre visible de la promoción de una línea.
  static List<OfferSaving> from(
    Iterable<Sale> sales,
    String Function(SaleItem item) promotionName,
  ) {
    final sums = <(bool, String), double>{};
    for (final sale in sales) {
      for (final item in sale.items) {
        final amount = ofLine(item).offer;
        if (amount <= 0) continue;
        final isCombo = item.saleComboId != null;
        final name = isCombo
            ? sale.combos
                      .where((c) => c.id == item.saleComboId)
                      .firstOrNull
                      ?.name ??
                  ''
            : promotionName(item);
        sums.update((isCombo, name), (v) => v + amount, ifAbsent: () => amount);
      }
    }
    return [
      for (final MapEntry(key: (isCombo, name), value: amount) in sums.entries)
        if (amount >= 0.005) OfferSaving(name, amount, isCombo: isCombo),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
  }

  /// Total rebajado con ofertas.
  static double total(Iterable<Sale> sales) => sales.fold(
    0,
    (t, s) => t + s.items.fold(0.0, (u, i) => u + ofLine(i).offer),
  );

  /// Lo mismo por feria o día suelto, con las claves del balance (DASH-003):
  /// el nombre de la feria o `aaaa-mm-dd`.
  static Map<String, List<OfferSaving>> byGroup(
    Iterable<Sale> sales,
    String Function(SaleItem item) promotionName,
  ) {
    final groups = <String, List<Sale>>{};
    for (final s in sales) {
      final day =
          '${s.date.year.toString().padLeft(4, '0')}-'
          '${s.date.month.toString().padLeft(2, '0')}-'
          '${s.date.day.toString().padLeft(2, '0')}';
      groups.putIfAbsent(s.fairName ?? day, () => []).add(s);
    }
    return {
      for (final MapEntry(:key, :value) in groups.entries)
        key: from(value, promotionName),
    };
  }
}
