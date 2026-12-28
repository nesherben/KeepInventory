import '../../promotions/domain/combo.dart';
import '../../promotions/domain/promotion.dart';
import 'manual_line_discount.dart';
import 'payment_method.dart';

export 'manual_line_discount.dart' show ManualDiscountType;
export 'payment_method.dart';

class SaleItem {
  final int? id;
  final int? saleId;
  final int productId;
  final String? productName;
  final int quantity;
  final double historicalPrice;
  final double originalPrice;
  final int? promotionId;
  // NUEVAS VARIABLES PARA CONGELAR LA PROMO
  final String? promoType;
  final int? promoThreshold;
  final double? promoDiscount;

  /// La promoción [promotionId] tal como está ahora (solo para su nombre);
  /// null si se borró. Las cuentas usan siempre lo congelado.
  final Promotion? currentPromotion;

  /// Combo de la venta al que pertenece esta línea (null = suelta).
  final int? saleComboId;

  /// Descuento manual de la línea (null = sin descuento). [historicalPrice]
  /// ya es el precio final por unidad; esto solo documenta de dónde viene.
  final ManualDiscountType? manualDiscountType;
  final double? manualDiscountValue;

  /// Coste unitario al venderse (SALES-024); null en una venta aún sin guardar.
  final double? unitCost;

  /// Se vendió como servicio (SALES-030): no gastó stock ni lo devuelve.
  final bool isService;

  SaleItem({
    this.id,
    this.saleId,
    required this.productId,
    this.productName,
    required this.quantity,
    required this.historicalPrice,
    this.originalPrice = 0.0,
    this.promotionId,
    this.promoType,
    this.promoThreshold,
    this.promoDiscount,
    this.currentPromotion,
    this.saleComboId,
    this.manualDiscountType,
    this.manualDiscountValue,
    this.unitCost,
    this.isService = false,
  });

  bool get hasManualDiscount =>
      manualDiscountType != null && (manualDiscountValue ?? 0) > 0;

  double get refundUnitPrice => originalPrice == 0 && historicalPrice > 0
      ? historicalPrice
      : originalPrice;
}

// Asegúrate de que SalePackItem también esté bien definido si lo tocaste:
class SalePackItem {
  final int? id;
  final int saleId;
  final int packId;
  final String? packName;
  final int quantity;
  final double historicalPrice;

  /// Coste de un pack (suma de componentes) al venderse (SALES-024).
  final double? unitCost;

  SalePackItem({
    this.id,
    required this.saleId,
    required this.packId,
    required this.packName,
    required this.quantity,
    required this.historicalPrice,
    this.unitCost,
  });
}

/// Combo aplicado en una venta, con su definición congelada: aunque luego
/// se edite o borre el combo, el ticket y las devoluciones no cambian.
class SaleCombo {
  final int? id;
  final int? comboId;
  final String name;

  /// Precio de un combo.
  final double price;

  /// Veces que se aplicó.
  final int quantity;
  final List<ComboSlot> slots;

  SaleCombo({
    this.id,
    this.comboId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.slots,
  });

  Combo get asCombo =>
      Combo(id: comboId, name: name, price: price, slots: slots);
}

/// Devolución parcial registrada en una venta.
class SaleRefund {
  final DateTime date;
  final double amount;

  /// Qué se devolvió ("1× Taza Bosque, 2× Llavero").
  final String summary;

  const SaleRefund({
    required this.date,
    required this.amount,
    required this.summary,
  });
}

class Sale {
  final int? id;
  final DateTime date;
  final double totalAmount;
  final String? fairName;
  final List<SaleItem> items;
  final List<SalePackItem> packItems; // <--- Nuevo para los packs vendidos
  final PaymentMethod paymentMethod;
  final List<SaleCombo> combos;
  final double adjustmentFactor;

  /// Devoluciones parciales ya hechas (la más antigua primero).
  final List<SaleRefund> refunds;

  /// Oculto en el historial (SALES-023): no se borra y sigue contando.
  final bool hidden;

  Sale({
    this.id,
    required this.date,
    required this.totalAmount,
    this.fairName,
    required this.items,
    this.packItems = const [],
    this.paymentMethod = PaymentMethod.defaultMethod,
    this.combos = const [],
    this.adjustmentFactor = 1.0,
    this.refunds = const [],
    this.hidden = false,
  });

  double get refundedAmount => refunds.fold(0.0, (t, r) => t + r.amount);

  /// Con otro método de pago (corregido en el historial, SALES-026).
  Sale withPaymentMethod(PaymentMethod value) => Sale(
    id: id,
    date: date,
    totalAmount: totalAmount,
    fairName: fairName,
    items: items,
    packItems: packItems,
    paymentMethod: value,
    combos: combos,
    adjustmentFactor: adjustmentFactor,
    refunds: refunds,
    hidden: hidden,
  );

  /// Copia del ticket con otra marca de oculto.
  Sale withHidden(bool value) => Sale(
    id: id,
    date: date,
    totalAmount: totalAmount,
    fairName: fairName,
    items: items,
    packItems: packItems,
    paymentMethod: paymentMethod,
    combos: combos,
    adjustmentFactor: adjustmentFactor,
    refunds: refunds,
    hidden: value,
  );
}
