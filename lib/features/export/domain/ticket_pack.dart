import '../../sales/domain/offer_savings.dart';
import '../../sales/domain/sale.dart';
import 'sales_export_tables.dart' show productCode, packCode;

/// Papel del paquete de tickets (EXP-012).
enum TicketPaper {
  /// A4 con varios tickets por hoja y marcas de corte.
  a4(null),

  /// Rollo térmico: un ticket por página. 58 mm es el de las impresoras
  /// portátiles por Bluetooth; 80 mm, el de los TPV de mostrador.
  roll58(58),
  roll80(80),
  roll112(112);

  const TicketPaper(this.rollWidthMm);

  /// Ancho del rollo en mm; null en A4.
  final int? rollWidthMm;

  bool get isRoll => rollWidthMm != null;

  static const rolls = [roll58, roll80, roll112];
}

/// Una línea del ticket: un producto o un pack.
class TicketLine {
  const TicketLine({
    required this.code,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.labelPrice,
    this.promoted,
    this.isService = false,
  });

  final String code;
  final String name;
  final int quantity;

  /// Precio cobrado por unidad (ya con el ajuste del ticket).
  final double unitPrice;

  /// Precio de etiqueta, solo si es mayor que el cobrado (rebaja).
  final double? labelPrice;

  /// La línea vendida, si la rebaja es de una promoción: de ella sale el
  /// nombre que se imprime debajo (PROMO-012).
  final SaleItem? promoted;

  /// Se vendió como servicio: lleva su indicativo (SALES-030).
  final bool isService;

  double get amount => unitPrice * quantity;
}

/// Un combo aplicado, con los productos que lo completaron.
class TicketCombo {
  const TicketCombo({
    required this.name,
    required this.quantity,
    required this.amount,
    required this.products,
  });

  final String name;
  final int quantity;
  final double amount;

  /// «2× Camiseta», sin precios: el combo cobra un precio fijo.
  final List<TicketLine> products;
}

class TicketRefund {
  const TicketRefund({
    required this.date,
    required this.amount,
    required this.summary,
  });

  final DateTime date;
  final double amount;
  final String summary;
}

/// Un ticket listo para pintar como recibo (EXP-012). Sin textos ni PDF.
class TicketModel {
  const TicketModel({
    required this.number,
    required this.date,
    required this.fairName,
    required this.payment,
    required this.lines,
    required this.combos,
    required this.refunds,
    required this.total,
  });

  /// Nº del ticket (el id de la venta).
  final int number;
  final DateTime date;
  final String? fairName;
  final PaymentMethod payment;
  final List<TicketLine> lines;
  final List<TicketCombo> combos;
  final List<TicketRefund> refunds;

  /// Total del ticket, igual que en el historial: ya sin lo devuelto.
  final double total;

  double get refunded => refunds.fold(0.0, (t, r) => t + r.amount);

  /// Lo que se cobró al vender, antes de devolver nada.
  double get charged => total + refunded;

  /// Contenido del código de barras: solo el nº, para localizarlo.
  String get barcodeText => '$number';

  /// Contenido del QR: `KI|nº|fecha|total en céntimos`.
  String get qrText =>
      'KI|$number|${date.toIso8601String()}|${(total * 100).round()}';

  factory TicketModel.fromSale(Sale s) {
    final factor = s.adjustmentFactor;
    TicketLine itemLine(SaleItem i, {bool priced = true}) {
      final price = i.historicalPrice * factor;
      final label = i.originalPrice > price + 0.005 ? i.originalPrice : null;
      return TicketLine(
        code: productCode(i.productId),
        name: i.productName ?? '',
        quantity: i.quantity,
        unitPrice: priced ? price : 0,
        labelPrice: priced ? label : null,
        promoted: priced && OfferSavings.ofLine(i).offer >= 0.005 ? i : null,
        isService: i.isService,
      );
    }

    return TicketModel(
      number: s.id ?? 0,
      date: s.date,
      fairName: s.fairName,
      payment: s.paymentMethod,
      lines: [
        for (final i in s.items)
          if (i.saleComboId == null) itemLine(i),
        for (final p in s.packItems)
          TicketLine(
            code: packCode(p.packId),
            name: p.packName ?? '',
            quantity: p.quantity,
            unitPrice: p.historicalPrice * factor,
          ),
      ],
      combos: [
        for (final c in s.combos)
          TicketCombo(
            name: c.name,
            quantity: c.quantity,
            amount: c.price * c.quantity * factor,
            products: [
              for (final i in s.items)
                if (i.saleComboId == c.id) itemLine(i, priced: false),
            ],
          ),
      ],
      refunds: [
        for (final r in s.refunds)
          TicketRefund(date: r.date, amount: r.amount, summary: r.summary),
      ],
      total: s.totalAmount,
    );
  }

  /// Los tickets del paquete: del más antiguo al más reciente.
  static List<TicketModel> pack(List<Sale> sales) {
    final sorted = [...sales]..sort((a, b) => a.date.compareTo(b.date));
    return [for (final s in sorted) TicketModel.fromSale(s)];
  }
}
