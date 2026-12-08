import '../../sales/domain/sale.dart';

/// Lo cobrado en una fecha con ventas (neto de devoluciones).
class CashTrendPoint {
  const CashTrendPoint(this.date, this.total);

  /// Día (año, mes, día; sin hora).
  final DateTime date;
  final double total;
}

/// Evolución de la tarjeta de caja (DASH-015): las últimas fechas con
/// ventas, sin contar los días vacíos (las ferias están muy separadas).
/// Lógica pura: se calcula con las ventas que el Inicio ya carga.
class DashboardCashTrend {
  const DashboardCashTrend._(this.points, [this.cumulative = const []]);

  static const int maxPoints = 5;

  /// De la fecha más antigua a la más reciente (máximo [maxPoints]).
  final List<CashTrendPoint> points;

  /// La última fecha con ventas, o null si no hay ninguna.
  CashTrendPoint? get last => points.isEmpty ? null : points.last;

  bool get isEmpty => points.isEmpty;

  /// Caja acumulada: el total antes de la primera de [points] y al cierre
  /// de cada una (una más que [points]), para la curva de la tarjeta.
  final List<double> cumulative;

  static const empty = DashboardCashTrend._([]);

  factory DashboardCashTrend.from(List<Sale> sales) {
    // Fechas locales, como el resumen de hoy (se guardan sin zona horaria)
    final byDay = <DateTime, double>{};
    for (final s in sales) {
      final day = DateTime(s.date.year, s.date.month, s.date.day);
      byDay[day] = (byDay[day] ?? 0) + s.totalAmount;
    }
    final days = byDay.keys.toList()..sort();
    final recent = days.length > maxPoints
        ? days.sublist(days.length - maxPoints)
        : days;
    // Acumulado antes de las fechas recientes y al cierre de cada una
    var running = 0.0;
    for (final d in days.take(days.length - recent.length)) {
      running += byDay[d]!;
    }
    final cumulative = [running];
    for (final d in recent) {
      running += byDay[d]!;
      cumulative.add(running);
    }
    return DashboardCashTrend._([
      for (final d in recent) CashTrendPoint(d, byDay[d]!),
    ], recent.isEmpty ? const [] : cumulative);
  }
}
