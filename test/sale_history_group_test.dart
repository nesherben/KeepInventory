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
