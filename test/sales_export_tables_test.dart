import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/domain/export_table.dart';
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
        unitCost: 1.5,
      ),
    ],
    packItems: [
      SalePackItem(
        saleId: 3,
        packId: 1,
        packName: 'Lote',
        quantity: 1,
        historicalPrice: 10,
        unitCost: 4,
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

  test('hidden tickets are in by default (EXP-002)', () {
    final sel = SalesSelection.from(all, const ExportOptions(), now);
    expect(sel.sales, [fairSale, daySale, hiddenSale]);
    expect(sel.hiddenExcluded, 0);
  });

  test('hidden tickets are left out when unticked and noted', () {
    final sel = SalesSelection.from(
      all,
      const ExportOptions(includeHidden: false),
      now,
    );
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

  List<Object?> plain(List<Object?> row) => row.map(Formula.plain).toList();

  test('summary groups by fair or day with payment columns', () {
    final sel = SalesSelection.from(
      all,
      const ExportOptions(includeHidden: false),
      now,
    );
    final t = SalesExportTables.build(sel, l)[0];
    expect(t.columns.map((c) => c.header), [
      l.exportColGroup,
      l.exportColDate,
      l.exportColTickets,
      l.exportColTotal,
      l.exportColCost,
      l.exportColProfit,
      l.exportColMargin,
      l.paymentCash,
      l.paymentCard,
    ]);
    // Coste: 2 tazas a 1,50 + 1 lote a 4 = 7; la chapa, sin coste
    expect(plain(t.rows[0]), [
      'Mercado',
      DateTime(2026, 12, 14),
      1,
      18.0,
      7.0,
      11.0,
      11 / 18,
      0.0,
      18.0,
    ]);
    expect(plain(t.rows[1]).sublist(2, 6), [1, 4.0, 0.0, 4.0]);
    expect(plain(t.totals!).sublist(2, 6), [2, 22.0, 7.0, 15.0]);
    // Todo lo calculado es fórmula sobre la hoja de tickets
    expect(
      (t.rows[0][3] as Formula).expression,
      r"SUMPRODUCT(('Tickets'!$K$2:$K$3=A2)*'Tickets'!$F$2:$F$3)",
    );
    expect((t.totals![3] as Formula).expression, 'SUBTOTAL(9,D2:D3)');
  });

  test('ticket totals and cost come from the lines sheet', () {
    final tables = SalesExportTables.build(SalesSelection([fairSale], 0), l);
    final row = tables[1].rows.single;
    expect(plain(row), [
      3,
      fairSale.date,
      fairSale.date,
      'Mercado',
      l.paymentCard,
      18.0,
      7.0,
      11.0,
      null,
      null,
      'Mercado',
    ]);
    expect(
      (row[5] as Formula).expression,
      r"SUMIF('Líneas'!$A$2:$A$3,A2,'Líneas'!$J$2:$J$3)",
    );
  });

  test('a ticket whose lines do not add up keeps the charged total', () {
    final tables = SalesExportTables.build(SalesSelection([hiddenSale], 0), l);
    expect(tables[1].rows.single[5], 100.0);
  });

  test('line amounts match the history (price × qty × adjustment)', () {
    final t = SalesExportTables.lines([fairSale], l);
    expect(t.rows, hasLength(2));
    final item = plain(t.rows[0]);
    expect(item[3], 'P-1');
    expect(item[4], 'Taza');
    expect(item[5], 'Combo verano');
    expect(item[6], 2);
    expect(item[7], closeTo(4.5, 1e-9));
    expect(item[8], 6.0);
    expect(item[9], closeTo(9, 1e-9));
    expect(item[10], 1.5);
    expect(item[11], 3.0);
    expect(item[12], closeTo(6, 1e-9));
    expect((t.rows[0][9] as Formula).expression, 'G2*H2');
    final pack = plain(t.rows[1]);
    expect(pack[2], l.exportTypePack);
    expect(pack[3], 'PK-1');
    expect(pack[9], closeTo(9, 1e-9));
    expect(Formula.plain(t.totals![9]), closeTo(18, 1e-9));
  });

  test('empty sales keep the headers and no totals', () {
    final tables = SalesExportTables.build(const SalesSelection([], 0), l);
    for (final t in tables) {
      expect(t.rows, isEmpty);
      expect(t.totals, isNull);
      expect(t.columns, isNotEmpty);
    }
  });

  test('inventory: active only when asked, by category then name, totals', () {
    final t = InventoryExportTable.build(
      [
        Product(name: 'zeta', units: 2, price: 5, cost: 2, categoryId: 1),
        Product(name: 'Sin cat', units: 1, price: 3, cost: 1),
        Product(
          id: 4,
          name: 'Alfa',
          units: 3,
          price: 4,
          cost: 1,
          categoryId: 1,
        ),
        Product(name: 'Borrado', units: 9, price: 9, cost: 9, isActive: false),
        Product(name: 'Bolsa', units: 1, price: 2, cost: 1, categoryId: 2),
      ],
      {1: 'Ropa', 2: 'Accesorios'},
      l,
      includeInactive: false,
    );
    expect(t.rows.map((r) => r[1]), ['Bolsa', 'Alfa', 'zeta', 'Sin cat']);
    expect(plain(t.rows[1]), [
      'P-4',
      'Alfa',
      'Ropa',
      3,
      1.0,
      4.0,
      3.0,
      12.0,
      9.0,
      l.exportStatusActive,
      l.itemTypeProduct,
    ]);
    expect(t.rows.last[2], isNull);
    expect(plain(t.totals!), [
      l.exportTotalRow,
      null,
      null,
      7,
      null,
      null,
      9.0,
      27.0,
      18.0,
      null,
      null,
    ]);
  });

  test('EXP-003: deactivated products are included by default, marked', () {
    final products = [
      Product(name: 'Taza', units: 2, price: 5, cost: 2),
      Product(name: 'Borrado', units: 1, price: 9, cost: 4, isActive: false),
    ];
    final t = InventoryExportTable.build(products, const {}, l);
    expect(t.rows.map((r) => r[1]), ['Borrado', 'Taza']);
    expect(t.columns[9].header, l.exportColStatus);
    expect(t.rows.map((r) => r[9]), [
      l.exportStatusInactive,
      l.exportStatusActive,
    ]);
    // Cuenta en los totales
    expect(plain(t.totals!)[3], 3);
    final off = InventoryExportTable.build(
      products,
      const {},
      l,
      includeInactive: false,
    );
    expect(off.rows.map((r) => r[1]), ['Taza']);
  });

  test('EXP-002 / EXP-003: hidden and deactivated are in by default', () {
    const o = ExportOptions();
    expect(o.includeHidden, isTrue);
    expect(o.includeInactive, isTrue);
  });
}
