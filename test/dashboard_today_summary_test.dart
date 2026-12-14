import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/dashboard/domain/dashboard_today_summary.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';

Sale _s(
  DateTime date,
  double total, {
  int? id,
  PaymentMethod method = PaymentMethod.cash,
}) => Sale(
  id: id,
  date: date,
  totalAmount: total,
  items: const [],
  paymentMethod: method,
);

Product _p(String name, int units) =>
    Product(name: name, units: units, price: 5, cost: 2);

void main() {
  final now = DateTime(2026, 11, 21, 15, 30);

  test('día sin ventas: ceros y sin último ticket', () {
    final r = DashboardTodaySummary.from(
      [_s(DateTime(2026, 11, 20, 12), 9)],
      [],
      now,
    );
    expect(r.total, 0);
    expect(r.ticketCount, 0);
    expect(r.lastTicket, isNull);
    expect(r.latestTickets, isEmpty);
  });

  test('23:59 y 00:00 cuentan como hoy; 23:59 de ayer no', () {
    final r = DashboardTodaySummary.from(
      [
        _s(DateTime(2026, 11, 21, 0, 0), 1),
        _s(DateTime(2026, 11, 21, 23, 59), 2),
        _s(DateTime(2026, 11, 20, 23, 59), 4),
        _s(DateTime(2026, 11, 22, 0, 0), 8),
      ],
      [],
      now,
    );
    expect(r.ticketCount, 2);
    expect(r.total, 3);
    expect(r.lastTicket!.date, DateTime(2026, 11, 21, 23, 59));
    expect(r.lastTicket!.amount, 2);
  });

  test('desglose por método solo con ventas de hoy', () {
    final r = DashboardTodaySummary.from(
      [
        _s(DateTime(2026, 11, 21, 9), 10),
        _s(DateTime(2026, 11, 21, 10), 5, method: PaymentMethod.bizum),
        _s(DateTime(2026, 11, 21, 11), 2.5, method: PaymentMethod.bizum),
        _s(DateTime(2026, 11, 20, 11), 99, method: PaymentMethod.paypal),
      ],
      [],
      now,
    );
    expect(r.byMethod[PaymentMethod.cash], 10);
    expect(r.byMethod[PaymentMethod.bizum], 7.5);
    expect(r.byMethod[PaymentMethod.paypal], 0);
  });

  test('últimos tickets: más reciente primero y máximo 5', () {
    final sales = [
      for (var h = 8; h < 15; h++)
        _s(DateTime(2026, 11, 21, h), h.toDouble(), id: h),
    ];
    final r = DashboardTodaySummary.from(sales, [], now);
    expect(r.ticketCount, 7);
    expect(r.latestTickets.length, 5);
    expect(r.latestTickets.first.id, 14);
    expect(r.latestTickets.last.id, 10);
  });

  test('por reponer: agotados primero y límites 0, 3 y 4 unidades', () {
    final r = DashboardTodaySummary.from([], [
      _p('ok', 4),
      _p('bajo3', 3),
      _p('agotado', 0),
      _p('bajo1', 1),
      _p('negativo', -1),
    ], now);
    expect(r.restock.map((p) => p.name), [
      'negativo',
      'agotado',
      'bajo1',
      'bajo3',
    ]);
    expect(r.outCount, 2);
  });

  group('comparación, ticket medio y devueltos', () {
    test('última fecha anterior con ventas, sumando sus tickets', () {
      final r = DashboardTodaySummary.from(
        [
          _s(DateTime(2026, 11, 21, 10), 30),
          _s(DateTime(2026, 10, 20, 11), 12),
          _s(DateTime(2026, 10, 20, 18), 8),
          _s(DateTime(2026, 9, 2, 12), 99),
        ],
        [],
        now,
      );
      expect(r.previousDay!.date, DateTime(2026, 10, 20));
      expect(r.previousDay!.total, 20);
    });

    test('sin fechas anteriores: sin comparación', () {
      final r = DashboardTodaySummary.from(
        [_s(DateTime(2026, 11, 21, 10), 30)],
        [],
        now,
      );
      expect(r.previousDay, isNull);
    });

    test('ticket medio sin contar los devueltos enteros', () {
      final refunded = Sale(
        date: DateTime(2026, 11, 21, 12),
        totalAmount: 0,
        items: const [],
        paymentMethod: PaymentMethod.cash,
        refunds: [
          SaleRefund(date: DateTime(2026, 11, 21, 13), amount: 5, summary: ''),
        ],
      );
      final r = DashboardTodaySummary.from(
        [
          _s(DateTime(2026, 11, 21, 10), 4),
          _s(DateTime(2026, 11, 21, 11), 9),
          refunded,
        ],
        [],
        now,
      );
      expect(r.ticketCount, 3);
      expect(r.averageTicket, 6.5);
      expect(r.lastTicket!.refunded, isTrue);
      expect(r.latestTickets.last.refunded, isFalse);
    });

    test('sin tickets: media 0', () {
      final r = DashboardTodaySummary.from([], [], now);
      expect(r.averageTicket, 0);
    });
  });

  test('devolución parcial: queda lo cobrado y se sabe lo devuelto', () {
    final partial = Sale(
      date: DateTime(2026, 11, 21, 12),
      totalAmount: 8,
      items: const [],
      paymentMethod: PaymentMethod.card,
      refunds: [
        SaleRefund(date: DateTime(2026, 11, 21, 13), amount: 4, summary: ''),
      ],
    );
    final r = DashboardTodaySummary.from([partial], [], now);
    final t = r.lastTicket!;
    expect(t.amount, 8);
    expect(t.refunded, isFalse);
    expect(t.partiallyRefunded, isTrue);
    expect(t.refundedAmount, 4);
    expect(t.method, PaymentMethod.card);
    expect(r.averageTicket, 8);
  });

  test('almacén: unidades y productos con stock; poco stock sin agotados', () {
    final r = DashboardTodaySummary.from([], [
      _p('a', 10),
      _p('b', 2),
      _p('c', 0),
      _p('d', 30),
    ], now);
    expect(r.stockUnits, 42);
    expect(r.stockProducts, 3);
    expect(r.outCount, 1);
    expect(r.lowCount, r.restock.length - 1);
    // coste 2 × unidades: d (60) > a (20) > b (4); c sin stock no sale
    expect(r.topStock.map((p) => p.name), ['d', 'a', 'b']);
  });
}
