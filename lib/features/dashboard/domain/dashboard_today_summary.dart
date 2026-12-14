import '../../inventory/domain/inventory_view.dart';
import '../../inventory/domain/product.dart';
import '../../sales/domain/sale.dart';

/// Último ticket del día (hora e importe).
class TodayTicket {
  const TodayTicket({
    required this.id,
    required this.date,
    required this.amount,
    this.refunded = false,
    this.method = PaymentMethod.defaultMethod,
    this.refundedAmount = 0,
  });

  /// Lo devuelto de este ticket (> 0 en devoluciones parciales o totales).
  final double refundedAmount;

  /// Devolución parcial: se devolvió algo pero aún queda importe cobrado.
  bool get partiallyRefunded => !refunded && refundedAmount > 0.004;

  /// Forma de pago del ticket.
  final PaymentMethod method;

  final int? id;
  final DateTime date;
  final double amount;

  /// Devuelto entero: queda a 0 € y tiene devoluciones.
  final bool refunded;
}

/// Lo cobrado en la última fecha con ventas anterior a hoy.
class PreviousSalesDay {
  const PreviousSalesDay(this.date, this.total);

  /// Día (año, mes, día; sin hora).
  final DateTime date;
  final double total;
}

/// Cifras de "hoy" y lista de productos por reponer para el Inicio del móvil.
/// Lógica pura: se calcula en Dart desde las ventas y productos ya cargados.
class DashboardTodaySummary {
  DashboardTodaySummary._({
    required this.total,
    required this.ticketCount,
    required this.byMethod,
    required this.latestTickets,
    required this.restock,
    required this.outCount,
    required this.averageTicket,
    this.previousDay,
    this.stockUnits = 0,
    this.stockProducts = 0,
    this.topStock = const [],
  });

  /// Unidades sueltas en el almacén y productos con stock (DASH-009).
  final int stockUnits;
  final int stockProducts;

  /// Productos con stock que más valen a coste (coste × unidades), de
  /// mayor a menor, máximo [maxTopStock].
  final List<Product> topStock;

  static const int maxTopStock = 5;

  /// Productos con poco stock (sin contar los agotados).
  int get lowCount => restock.length - outCount;

  /// Ticket medio de hoy: los tickets devueltos enteros no cuentan.
  final double averageTicket;

  /// Última fecha con ventas antes de hoy, para comparar (null si no hay).
  final PreviousSalesDay? previousDay;

  /// Total cobrado hoy (las devoluciones ya están descontadas en el total).
  final double total;
  final int ticketCount;

  /// Importe de hoy por método de pago (todos los métodos, 0 si no hay).
  final Map<PaymentMethod, double> byMethod;

  /// Tickets de hoy, del más reciente al más antiguo (máximo [maxTickets]).
  final List<TodayTicket> latestTickets;

  /// Productos con stock bajo o agotado, los agotados primero.
  final List<Product> restock;
  final int outCount;

  static const int maxTickets = 5;

  TodayTicket? get lastTicket =>
      latestTickets.isEmpty ? null : latestTickets.first;

  /// Los límites del día son locales (las fechas se guardan sin zona horaria).
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _isRefunded(Sale s) =>
      s.totalAmount.abs() < 0.005 && s.refundedAmount > 0;

  factory DashboardTodaySummary.from(
    List<Sale> sales,
    List<Product> products,
    DateTime now,
  ) {
    final today = sales.where((s) => isSameDay(s.date, now)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final byMethod = PaymentMethod.totalsOf(today);
    final restock =
        products.where((p) => StockLevel.of(p.units) != StockLevel.ok).toList()
          ..sort((a, b) {
            final byLevel = (StockLevel.of(a.units) == StockLevel.out ? 0 : 1)
                .compareTo(StockLevel.of(b.units) == StockLevel.out ? 0 : 1);
            if (byLevel != 0) return byLevel;
            final byUnits = a.units.compareTo(b.units);
            return byUnits != 0
                ? byUnits
                : a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
    final total = today.fold(0.0, (t, s) => t + s.totalAmount);
    final paid = today.where((s) => !_isRefunded(s)).length;
    // Última fecha anterior a hoy con ventas
    final todayStart = DateTime(now.year, now.month, now.day);
    DateTime? prevDay;
    var prevTotal = 0.0;
    for (final s in sales) {
      final day = DateTime(s.date.year, s.date.month, s.date.day);
      if (!day.isBefore(todayStart)) continue;
      if (prevDay == null || day.isAfter(prevDay)) {
        prevDay = day;
        prevTotal = 0;
      }
      if (day == prevDay) prevTotal += s.totalAmount;
    }
    final inStock = products.where((p) => p.units > 0);
    return DashboardTodaySummary._(
      total: total,
      stockUnits: inStock.fold(0, (t, p) => t + p.units),
      stockProducts: inStock.length,
      topStock:
          (inStock.toList()..sort(
                (a, b) => (b.cost * b.units).compareTo(a.cost * a.units),
              ))
              .take(maxTopStock)
              .toList(),
      averageTicket: paid == 0 ? 0 : total / paid,
      previousDay: prevDay == null
          ? null
          : PreviousSalesDay(prevDay, prevTotal),
      ticketCount: today.length,
      byMethod: byMethod,
      latestTickets: [
        for (final s in today.take(maxTickets))
          TodayTicket(
            id: s.id,
            date: s.date,
            amount: s.totalAmount,
            refunded: _isRefunded(s),
            method: s.paymentMethod,
            refundedAmount: s.refundedAmount,
          ),
      ],
      restock: restock,
      outCount: restock
          .where((p) => StockLevel.of(p.units) == StockLevel.out)
          .length,
    );
  }
}
