import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/features/sales/presentation/sale_history_group.dart';

void main() {
  group('filterAndGroupSales', () {
    final recentFairSale = _sale(
      id: 3,
      date: DateTime(2026, 10, 3),
      fairName: 'Autumn Fair',
      productName: 'Red mug',
      total: 10,
    );
    final olderFairSale = _sale(
      id: 2,
      date: DateTime(2026, 10, 2),
      fairName: 'Autumn Fair',
      productName: 'Blue mug',
      total: 5,
    );
    final standaloneSale = _sale(
      id: 1,
      date: DateTime(2026, 10, 1),
      productName: 'Brush',
      total: 3,
    );

    test('preserves insertion order and date prefixes when grouping', () {
      final groups = filterAndGroupSales([
        recentFairSale,
        olderFairSale,
        standaloneSale,
      ], '');

      expect(groups.map((group) => group.label).toList(), [
        'Autumn Fair',
        '01/10/2026',
      ]);
      expect(groups.first.sales, [recentFairSale, olderFairSale]);
      expect(groups.first.datePrefix, '2026-10-02');
      expect(groups.first.total, 15);
      expect(groups.first.fairName, 'Autumn Fair');
      expect(groups.last.isFair, isFalse);
    });

    test('filters by product name without changing group identity', () {
      final groups = filterAndGroupSales([
        recentFairSale,
        olderFairSale,
        standaloneSale,
      ], 'RED MUG');

      expect(groups, hasLength(1));
      expect(groups.single.label, 'Autumn Fair');
      expect(groups.single.isFair, isTrue);
      expect(groups.single.sales, [recentFairSale]);
    });

    group('hidden tickets', () {
      final hiddenFairSale = olderFairSale.withHidden(true);
      final hiddenStandalone = standaloneSale.withHidden(true);
      final sales = [recentFairSale, hiddenFairSale, hiddenStandalone];

      test('keep counting in the total but are not shown', () {
        final groups = filterAndGroupSales(sales, '');

        expect(groups, hasLength(1));
        final fair = groups.single;
        expect(fair.sales, [recentFairSale]);
        expect(fair.allSales, [recentFairSale, hiddenFairSale]);
        expect(fair.total, 15);
        expect(fair.hiddenCount, 1);
      });

      test('a group with every ticket hidden disappears', () {
        final groups = filterAndGroupSales(sales, '');

        expect(groups.map((g) => g.label), isNot(contains('01/10/2026')));
      });

      test('are shown with showHidden', () {
        final groups = filterAndGroupSales(sales, '', showHidden: true);

        expect(groups, hasLength(2));
        expect(groups.first.sales, [recentFairSale, hiddenFairSale]);
        expect(groups.first.hiddenCount, 0);
        expect(groups.last.sales, [hiddenStandalone]);
      });

      test('are only found by number with showHidden', () {
        expect(filterAndGroupSales(sales, '1'), isEmpty);
        expect(filterAndGroupSales(sales, '1', showHidden: true).single.sales, [
          hiddenStandalone,
        ]);
      });
    });
  });

  test('filtro de ferias y días sueltos, también al buscar', () {
    Sale sale(int id, String? fair) => Sale(
      id: id,
      date: DateTime(2026, 10, id),
      totalAmount: 1,
      items: const [],
      fairName: fair,
    );
    final sales = [sale(3, 'Salón'), sale(2, null), sale(1, '')];
    List<String> keys(SaleGroupFilter filter, [String query = '']) => [
      for (final g in filterAndGroupSales(sales, query, filter: filter)) g.key,
    ];
    expect(keys(SaleGroupFilter.all), hasLength(3));
    expect(keys(SaleGroupFilter.fairs), ['fair:Salón']);
    expect(keys(SaleGroupFilter.days), ['day:02/10/2026', 'day:01/10/2026']);
    expect(keys(SaleGroupFilter.days, '3'), isEmpty);
  });

  test('en una feria el ticket dice también su día', () {
    String when(String? fair, DateTime date) => ticketWhen(
      Sale(id: 1, date: date, totalAmount: 1, items: const [], fairName: fair),
      now: DateTime(2026, 12, 23),
    );
    final saturday = DateTime(2026, 10, 3, 9, 5);
    expect(when('Salón', saturday), '03/10 09:05');
    expect(when('Salón', DateTime(2026, 10, 4, 18)), '04/10 18:00');
    // De otro año: la misma feria puede repetirse
    expect(when('Salón', DateTime(2025, 10, 4, 18)), '04/10/2025 18:00');
    // Un día suelto ya lleva la fecha en su cabecera
    expect(when(null, saturday), '09:05');
    expect(when('', saturday), '09:05');
  });
}

Sale _sale({
  required int id,
  required DateTime date,
  String? fairName,
  required String productName,
  required double total,
}) {
  return Sale(
    id: id,
    date: date,
    totalAmount: total,
    fairName: fairName,
    items: [
      SaleItem(
        productId: id,
        productName: productName,
        quantity: 1,
        historicalPrice: total,
      ),
    ],
  );
}
