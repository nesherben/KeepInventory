import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/dashboard/domain/dashboard_cash_trend.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';

Sale _s(DateTime date, double total) => Sale(
  date: date,
  totalAmount: total,
  items: const [],
  paymentMethod: PaymentMethod.cash,
);

void main() {
  test('sin ventas: vacío y sin última fecha', () {
    final t = DashboardCashTrend.from([]);
    expect(t.isEmpty, isTrue);
    expect(t.last, isNull);
  });

  test('ferias separadas: últimas 5 fechas, sin huecos y en orden', () {
    final t = DashboardCashTrend.from([
      _s(DateTime(2026, 10, 20, 18), 40),
      _s(DateTime(2026, 1, 10, 12), 99), // la más antigua: fuera
      _s(DateTime(2026, 5, 3, 11), 10),
      _s(DateTime(2026, 6, 14, 12), 20),
      _s(DateTime(2026, 9, 2, 17), 30),
      _s(DateTime(2026, 6, 15, 13), 25),
    ]);
    expect(t.points.map((p) => p.date).toList(), [
      DateTime(2026, 5, 3),
      DateTime(2026, 6, 14),
      DateTime(2026, 6, 15),
      DateTime(2026, 9, 2),
      DateTime(2026, 10, 20),
    ]);
    expect(t.last!.total, 40);
  });

  test('varias ventas del mismo día se suman (00:00 y 23:59)', () {
    final t = DashboardCashTrend.from([
      _s(DateTime(2026, 11, 21, 0, 0), 5),
      _s(DateTime(2026, 11, 21, 23, 59), 7.5),
      _s(DateTime(2026, 11, 20, 23, 59), 1),
    ]);
    expect(t.points.length, 2);
    expect(t.last!.date, DateTime(2026, 11, 21));
    expect(t.last!.total, 12.5);
  });

  test('pocas fechas: solo esas', () {
    final t = DashboardCashTrend.from([
      _s(DateTime(2026, 3, 1), 4),
      _s(DateTime(2026, 3, 8), 6),
    ]);
    expect(t.points.length, 2);
  });

  test('día con todo devuelto: cuenta con 0', () {
    final t = DashboardCashTrend.from([
      _s(DateTime(2026, 3, 1), 4),
      _s(DateTime(2026, 3, 8), 0),
    ]);
    expect(t.last!.date, DateTime(2026, 3, 8));
    expect(t.last!.total, 0);
  });

  test('acumulado: antes de las 5 fechas y al cierre de cada una', () {
    final t = DashboardCashTrend.from([
      _s(DateTime(2026, 1, 10), 99), // anterior: forma el punto de partida
      _s(DateTime(2026, 5, 3), 10),
      _s(DateTime(2026, 6, 14), 20),
      _s(DateTime(2026, 6, 15), 25),
      _s(DateTime(2026, 9, 2), 30),
      _s(DateTime(2026, 10, 20), 40),
    ]);
    expect(t.cumulative, [99, 109, 129, 154, 184, 224]);
  });

  test('acumulado con una sola fecha: de 0 al total', () {
    final t = DashboardCashTrend.from([_s(DateTime(2026, 3, 1), 12)]);
    expect(t.cumulative, [0, 12]);
    expect(DashboardCashTrend.from([]).cumulative, isEmpty);
  });
}
