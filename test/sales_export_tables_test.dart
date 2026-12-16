import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/domain/inventory_export_table.dart';
import 'package:keepinventory/features/export/domain/sales_export_tables.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  late AppLocalizations l;
  setUpAll(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });
  final now = DateTime(2026, 12, 16);

  final fairSale = Sale(
    id: 3,
    date: DateTime(2026, 12, 14, 12, 30),
    totalAmount: 18,
    fairName: 'Mercado',
    paymentMethod: PaymentMethod.card,
    adjustmentFactor: 0.9,
    combos: [
      SaleCombo(
        id: 7,
        name: 'Combo verano',
        price: 10,
        quantity: 1,
        slots: const [],
      ),
    ],
    items: [
      SaleItem(
        productId: 1,
        productName: 'Taza',
        quantity: 2,
        historicalPrice: 5,
        originalPrice: 6,
        saleComboId: 7,
      ),
    ],
    packItems: [
      SalePackItem(
        saleId: 3,
        packId: 1,
        packName: 'Lote',
        quantity: 1,
        historicalPrice: 10,
      ),
    ],
  );
  final daySale = Sale(
    id: 2,
    date: DateTime(2026, 12, 10, 9, 5),
    totalAmount: 4,
    items: [
      SaleItem(
        productId: 2,
        productName: 'Chapa',
        quantity: 1,
        historicalPrice: 4,
      ),
    ],
  );
  final hiddenSale = Sale(
    id: 1,
    date: DateTime(2026, 12, 10, 8),
    totalAmount: 100,
    hidden: true,
    items: const [],
  );
  final all = [fairSale, daySale, hiddenSale];

  test('hidden tickets are left out by default and noted', () {
    final sel = SalesSelection.from(all, const ExportOptions(), now);
    expect(sel.sales, [fairSale, daySale]);
    expect(sel.hiddenExcluded, 1);
    final tables = SalesExportTables.build(sel, l);
    expect(tables[0].note, l.exportHiddenExcluded(1));

    final withHidden = SalesSelection.from(
      all,
      const ExportOptions(includeHidden: true),
      now,
    );
    expect(withHidden.sales, hasLength(3));
    expect(withHidden.hiddenExcluded, 0);
  });

  test('period filters the sales', () {
    final sel = SalesSelection.from(
      all,
      const ExportOptions(period: ExportPeriod.fair('Mercado')),
      now,
    );
    expect(sel.sales, [fairSale]);
  });

  test('summary groups by fair or day with payment columns', () {
    final sel = SalesSelection.from(all, const ExportOptions(), now);
    final t = SalesExportTables.summary(sel.sales, l);
    expect(t.columns.map((c) => c.header), [
      l.exportColGroup,
      l.exportColDate,
      l.exportColTickets,
      l.exportColTotal,
      l.paymentCash,
      l.paymentCard,
    ]);
    expect(t.rows, [
      ['Mercado', DateTime(2026, 12, 14), 1, 18.0, 0.0, 18.0],
      ['10/12/2026', DateTime(2026, 12, 10), 1, 4.0, 4.0, 0.0],
    ]);
    expect(t.totals, [l.exportTotalRow, null, 2, 22.0, 4.0, 18.0]);
  });

  test('ticket rows', () {
    final t = SalesExportTables.tickets([fairSale], l);
    expect(t.rows.single, [
      3,
      fairSale.date,
      fairSale.date,
      'Mercado',
      l.paymentCard,
      18.0,
      null,
      null,
    ]);
  });

  test('line amounts match the history (price × qty × adjustment)', () {
    final t = SalesExportTables.lines([fairSale], l);
    expect(t.rows, hasLength(2));
    final item = t.rows[0];
    expect(item[3], 'Taza');
    expect(item[4], 'Combo verano');
    expect(item[5], 2);
    expect(item[6], closeTo(4.5, 1e-9));
    expect(item[7], 6.0);
    expect(item[8], closeTo(9, 1e-9));
    final pack = t.rows[1];
    expect(pack[2], l.exportTypePack);
    expect(pack[8], closeTo(9, 1e-9));
    expect(t.totals![8], closeTo(18, 1e-9));
  });

  test('empty sales keep the headers and no totals', () {
    final t = SalesExportTables.tickets(const [], l);
    expect(t.rows, isEmpty);
    expect(t.totals, isNull);
    expect(t.columns, isNotEmpty);
  });

  test('inventory: active only, by category then name, with totals', () {
    final t = InventoryExportTable.build(
      [
        Product(name: 'zeta', units: 2, price: 5, cost: 2, categoryId: 1),
        Product(name: 'Sin cat', units: 1, price: 3, cost: 1),
        Product(name: 'Alfa', units: 3, price: 4, cost: 1, categoryId: 1),
        Product(name: 'Borrado', units: 9, price: 9, cost: 9, isActive: false),
        Product(name: 'Bolsa', units: 1, price: 2, cost: 1, categoryId: 2),
      ],
      {1: 'Ropa', 2: 'Accesorios'},
      l,
    );
    expect(t.rows.map((r) => r[0]), ['Bolsa', 'Alfa', 'zeta', 'Sin cat']);
    expect(t.rows[1], ['Alfa', 'Ropa', 3, 1.0, 4.0, 3.0, 12.0]);
    expect(t.rows.last[1], isNull);
    expect(t.totals, [l.exportTotalRow, null, 7, null, null, 9.0, 27.0]);
  });
}
