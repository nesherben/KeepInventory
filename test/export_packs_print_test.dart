import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/data/export_service.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_table.dart';
import 'package:keepinventory/features/export/domain/inventory_export_table.dart';
import 'package:keepinventory/features/export/domain/packs_export_table.dart';
import 'package:keepinventory/features/export/domain/sales_export_tables.dart';
import 'package:keepinventory/features/export/domain/simulator_sheet.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  late AppLocalizations l;
  setUpAll(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });

  final products = [
    Product(id: 1, name: 'Taza', units: 10, price: 8, cost: 4, categoryId: 1),
    Product(id: 2, name: 'Pin', units: 5, price: 2, cost: 1),
  ];
  final packs = [
    Pack(
      id: 7,
      name: 'Regalo',
      price: 15,
      units: 3,
      items: [
        PackItem(productId: 1, productName: 'Taza', quantity: 2, unitCost: 4),
        PackItem(productId: 2, productName: 'Pin', quantity: 1, unitCost: 1),
      ],
    ),
    Pack(id: 8, name: 'Agotado', price: 9, units: 0, items: const []),
  ];
  final sale = Sale(
    id: 1,
    date: DateTime(2026, 12, 19, 10),
    totalAmount: 10,
    paymentMethod: PaymentMethod.cash,
    fairName: 'Rastro',
    items: [
      SaleItem(
        productId: 1,
        productName: 'Taza',
        quantity: 1,
        historicalPrice: 8,
      ),
      SaleItem(
        productId: 2,
        productName: 'Pin',
        quantity: 1,
        historicalPrice: 2,
      ),
    ],
  );
  final data = ExportData(
    sales: [sale],
    products: products,
    categoryNames: const {1: 'Tazas'},
    packs: packs,
  );

  List<Object?> plain(List<Object?> row) => [
    for (final v in row) Formula.plain(v),
  ];

  test('EXP-003: los packs van en su tabla, con lo que llevan', () {
    final t = PacksExportTable.build(packs, l);
    expect(plain(t.rows.first).sublist(1, 4), ['Agotado', '', 0]);
    expect(plain(t.rows.last), [
      'PK-7',
      'Regalo',
      '2× Taza, 1× Pin',
      3,
      9,
      15,
      27,
      45,
      18,
    ]);
    expect(plain(t.totals!), ['Total', null, null, 3, null, null, 27, 45, 18]);
  });

  test('EXP-003: el inventario acaba con lo mismo que el Inicio', () {
    final t = InventoryExportTable.build(products, const {}, l, packs: packs);
    // Productos 45 € + packs 27 €; 90 € + 45 €
    expect(plain(t.totals!)[6], 45);
    expect(plain(t.footer.first).sublist(6, 9), [27, 45, 18]);
    expect(plain(t.footer.last).sublist(6, 9), [72, 135, 63]);
    expect(
      (t.footer.last[6]! as Formula).expression,
      'SUM(G2:G3)+G5',
      reason: 'fila 4 = total, fila 5 = packs',
    );
    expect(InventoryExportTable.build(products, const {}, l).footer, isEmpty);
  });

  test('EXP-008: el simulador parte de productos y packs', () {
    final inventory = InventoryExportTable.build(
      products,
      const {},
      l,
      packs: packs,
    );
    final s = SimulatorSheet.build(products, inventory, l, packs: packs);
    final units = s.rows[13][1]!.value as Formula;
    expect(units.value, 18);
    expect(units.expression, contains("+SUM('Packs'!"));
    expect(Formula.plain(s.rows[14][1]!.value), 135);
    expect(Formula.plain(s.rows[15][1]!.value), 72);
  });

  test('EXP-002: cada línea lleva su feria, pago y categoría', () {
    final t = SalesExportTables.lines(
      [sale],
      l,
      categories: const {1: 'Tazas'},
    );
    expect(t.rows.first.sublist(13), ['Rastro', 'Efectivo', 'Tazas']);
    expect(t.rows.last.sublist(13), ['Rastro', 'Efectivo', null]);
    for (final row in [...t.rows, t.totals!]) {
      expect(row, hasLength(t.columns.length));
    }
  });

  test(
    'EXP-005: el CSV añade el archivo de packs y no lleva totales',
    () async {
      final files = await ExportService().build(
        const ExportOptions(format: ExportFormat.csv),
        data,
        l,
        'es',
      );
      expect(files, hasLength(5));
      expect(files.last.name, contains('packs'));
      for (final f in files) {
        expect(utf8.decode(f.bytes), isNot(contains('\nTotal;')));
      }
    },
  );

  test(
    'EXP-004: se imprime en horizontal, a lo ancho y con cabecera',
    () async {
      final file = (await ExportService().build(
        const ExportOptions(format: ExportFormat.xlsx),
        data,
        l,
        'es',
      )).single;
      final zip = ZipDecoder().decodeBytes(file.bytes);
      String read(String name) =>
          utf8.decode(zip.findFile(name)!.content as List<int>);
      final workbook = read('xl/workbook.xml');
      expect(workbook, contains(r"'Packs'!$1:$1</definedName>"));
      expect('Print_Titles'.allMatches(workbook), hasLength(5));

      final tickets = read('xl/worksheets/sheet2.xml');
      // El orden de los elementos es obligatorio en el formato
      final order = [
        '<sheetPr>',
        '<sheetViews>',
        '<cols>',
        '<sheetData>',
        '<autoFilter',
        '<pageMargins',
        '<pageSetup',
        '<headerFooter>',
      ].map(tickets.indexOf).toList();
      expect(order, everyElement(greaterThan(0)));
      expect(order, [...order]..sort());
      expect(tickets, contains('orientation="landscape" fitToWidth="1"'));
      // Nº de ticket a la izquierda; «Total» encima de sus importes
      expect(tickets, contains('<c r="A2" s="18">'));
      expect(tickets, contains('<c r="F1" t="inlineStr" s="17">'));
      expect(read('xl/worksheets/sheet6.xml'), contains('"portrait"'));
    },
  );
}
