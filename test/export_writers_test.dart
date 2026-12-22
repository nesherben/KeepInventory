import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/data/csv_writer.dart';
import 'package:keepinventory/features/export/data/export_service.dart';
import 'package:keepinventory/features/export/data/xlsx_writer.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/domain/export_table.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:xml/xml.dart';

final _table = ExportTable(
  title: 'Tickets',
  fileId: 'tickets',
  columns: const [
    ExportColumn('Nombre', ExportCellType.text),
    ExportColumn('Fecha', ExportCellType.date),
    ExportColumn('Hora', ExportCellType.time),
    ExportColumn('Uds.', ExportCellType.integer),
    ExportColumn('Total', ExportCellType.money),
  ],
  rows: [
    [
      'Taza; "grande"',
      DateTime(2026, 12, 2, 14, 5),
      DateTime(2026, 12, 2, 14, 5),
      3,
      1234.5,
    ],
    [
      'A & B <ñ> 🎉',
      DateTime(2026, 1, 9),
      DateTime(2026, 1, 9, 9),
      1,
      0.1 + 0.2,
    ],
    [null, null, null, null, null],
  ],
  totals: const ['Total', null, null, 4, 1234.8],
  note: '1 ticket oculto no incluido',
);

void main() {
  group('CsvWriter', () {
    test('Spanish: BOM, semicolons, decimal comma and quoting', () {
      final bytes = CsvWriter.write(_table, locale: 'es');
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      final lines = utf8.decode(bytes.sublist(3)).split('\r\n');
      expect(lines[0], 'Nombre;Fecha;Hora;Uds.;Total');
      expect(lines[1], '"Taza; ""grande""";02/12/2026;14:05;3;1234,50');
      expect(lines[2], 'A & B <ñ> 🎉;09/01/2026;09:00;1;0,30');
      expect(lines[3], ';;;;');
      // Sin fila de totales: otro programa la sumaría como una venta más
      expect(lines.skip(4).join(), isEmpty);
    });

    test('English: commas and decimal point', () {
      final bytes = CsvWriter.write(_table, locale: 'en');
      final lines = utf8.decode(bytes.sublist(3)).split('\r\n');
      expect(
        lines[1],
        'Taza; "grande",2026-12-02,14:05,3,1234.50'.replaceFirst(
          'Taza; "grande"',
          '"Taza; ""grande"""',
        ),
      );
    });
  });

  group('XlsxWriter', () {
    test('writes a valid workbook with styles, frozen header and filter', () {
      final bytes = XlsxWriter.write([
        _table,
        ExportTable(
          title: 'Tickets',
          fileId: 'x',
          columns: const [ExportColumn('A', ExportCellType.text)],
          rows: const [],
        ),
      ], locale: 'es');
      final zip = ZipDecoder().decodeBytes(bytes);
      String part(String name) =>
          utf8.decode(zip.findFile(name)!.content as List<int>);

      for (final f in zip.files) {
        if (f.name.endsWith('.xml') || f.name.endsWith('.rels')) {
          expect(
            () => XmlDocument.parse(utf8.decode(f.content as List<int>)),
            returnsNormally,
            reason: f.name,
          );
        }
      }
      final workbook = XmlDocument.parse(part('xl/workbook.xml'));
      final names = workbook
          .findAllElements('sheet')
          .map((e) => e.getAttribute('name'))
          .toList();
      expect(names, ['Tickets', 'Tickets 2']);

      final sheet = part('xl/worksheets/sheet1.xml');
      expect(sheet, contains('state="frozen"'));
      expect(sheet, contains('<autoFilter ref="A1:E4"/>'));
      expect(sheet, contains('A &amp; B &lt;ñ&gt; 🎉'));
      // Importe como número redondeado a céntimos, no como texto
      expect(sheet, contains('<c r="E3" s="2"><v>0.3</v></c>'));
      // 02/12/2026 = serial 46358 de Excel
      expect(sheet, contains('<c r="B2" s="3"><v>46358.0</v></c>'));
      expect(sheet, contains('1 ticket oculto no incluido'));
      expect(part('xl/styles.xml'), contains('dd/mm/yyyy'));
    });
  });

  group('formulas and free sheets', () {
    const table = ExportTable(
      title: 'Líneas',
      fileId: 'lineas',
      columns: [
        ExportColumn('Nombre', ExportCellType.text),
        ExportColumn('Total', ExportCellType.money),
        ExportColumn('Margen', ExportCellType.percent),
      ],
      rows: [
        ['=2+2', Formula('A1*"x"<2', 3.0), 0.25],
      ],
    );

    test('xlsx writes the formula and its value; text stays text', () {
      final zip = ZipDecoder().decodeBytes(
        XlsxWriter.write(
          [table],
          locale: 'es',
          sheets: const [
            ExportSheet(
              title: 'Simulador',
              widths: [30, 12],
              rows: [
                [
                  SheetCell('Gastos', SheetStyle.label),
                  SheetCell(5, SheetStyle.inputMoney),
                ],
                [
                  null,
                  SheetCell(Formula('B1', 'No se cubren'), SheetStyle.integer),
                ],
              ],
            ),
          ],
        ),
      );
      String part(String name) =>
          utf8.decode(zip.findFile(name)!.content as List<int>);
      final sheet = part('xl/worksheets/sheet1.xml');
      expect(sheet, contains('<f>A1*&quot;x&quot;&lt;2</f><v>3.0</v></c>'));
      expect(
        sheet,
        contains('<c r="A2" t="inlineStr"><is><t xml:space="preserve">=2+2'),
      );
      final free = part('xl/worksheets/sheet2.xml');
      expect(free, contains('<c r="B1" s="12"><v>5</v></c>'));
      expect(free, contains('t="str"><f>B1</f><v>No se cubren</v>'));
      expect(() => XmlDocument.parse(free), returnsNormally);
      expect(part('xl/workbook.xml'), contains('name="Simulador"'));
    });

    test('csv writes values, never formulas', () {
      final lines = utf8
          .decode(CsvWriter.write(table, locale: 'es').sublist(3))
          .split('\r\n');
      expect(lines[1], "'=2+2;3,00;25,00%");
    });
  });

  group('ExportService', () {
    late AppLocalizations l;
    setUpAll(() async {
      l = await AppLocalizations.delegate.load(const Locale('es'));
    });
    final service = ExportService(clock: () => DateTime(2026, 12, 16, 9));
    final data = ExportData(
      sales: [
        Sale(
          id: 1,
          date: DateTime(2026, 12, 3, 11),
          totalAmount: 12.5,
          fairName: 'Mercado',
          items: [
            SaleItem(
              productId: 1,
              productName: 'Taza',
              quantity: 1,
              historicalPrice: 12.5,
            ),
          ],
        ),
      ],
      products: [Product(name: 'Taza', units: 4, price: 12.5, cost: 5)],
    );

    test('file names', () async {
      final xlsx = await service.build(
        const ExportOptions(
          inventory: false,
          period: ExportPeriod.thisMonth(),
          format: ExportFormat.xlsx,
        ),
        data,
        l,
        'es',
      );
      expect(xlsx.single.name, 'KeepInventory_ventas_2026-12.xlsx');

      final inventoryOnly = await service.build(
        const ExportOptions(sales: false, format: ExportFormat.xlsx),
        data,
        l,
        'es',
      );
      expect(
        inventoryOnly.single.name,
        'KeepInventory_inventario_2026-12-16.xlsx',
      );

      final csv = await service.build(
        const ExportOptions(format: ExportFormat.csv),
        data,
        l,
        'es',
      );
      expect(csv.map((f) => f.name), [
        'KeepInventory_resumen_todo_2026-12-16.csv',
        'KeepInventory_tickets_todo_2026-12-16.csv',
        'KeepInventory_líneas_todo_2026-12-16.csv',
        'KeepInventory_inventario_todo_2026-12-16.csv',
      ]);
    });

    test('PDF report is generated with the bundled fonts', () async {
      Future<pw.Font> font(String name) async => pw.Font.ttf(
        (await File('assets/fonts/$name').readAsBytes()).buffer.asByteData(),
      );
      final files = await service.build(
        const ExportOptions(format: ExportFormat.pdf),
        data,
        l,
        'es',
        pdfFonts: (
          await font('Roboto-Regular.ttf'),
          await font('Roboto-Bold.ttf'),
        ),
      );
      expect(files.single.name, 'KeepInventory_datos_todo_2026-12-16.pdf');
      expect(ascii.decode(files.single.bytes.sublist(0, 4)), '%PDF');
      expect(files.single.bytes.length, greaterThan(1000));
    });

    test('PDF with many tickets, ticket list and stock only', () async {
      Future<pw.Font> font(String name) async => pw.Font.ttf(
        (await File('assets/fonts/$name').readAsBytes()).buffer.asByteData(),
      );
      final fonts = (
        await font('Roboto-Regular.ttf'),
        await font('Roboto-Bold.ttf'),
      );
      final many = ExportData(
        sales: [
          for (var i = 1; i <= 120; i++)
            Sale(
              id: i,
              date: DateTime(2026, 1 + i % 11, 1 + i % 27),
              totalAmount: i % 13 + 1,
              fairName: i.isEven ? 'Feria con un nombre muy largo $i' : null,
              paymentMethod: PaymentMethod.values[i % 3],
              items: [
                SaleItem(
                  productId: i % 15,
                  productName: 'Producto ${i % 15}',
                  quantity: 1,
                  historicalPrice: i % 13 + 1,
                  unitCost: i % 5,
                ),
              ],
            ),
        ],
        products: [
          for (var i = 0; i < 80; i++)
            Product(name: 'Producto $i', units: i % 7, price: 5, cost: 2),
        ],
        packs: [
          Pack(
            name: 'Pack regalo',
            price: 15,
            units: 4,
            items: [
              PackItem(
                productId: 1,
                productName: 'Producto 1',
                quantity: 2,
                unitCost: 2,
              ),
            ],
          ),
        ],
      );
      for (final options in const [
        ExportOptions(format: ExportFormat.pdf, ticketList: true),
        ExportOptions(format: ExportFormat.pdf, sales: false),
        ExportOptions(format: ExportFormat.pdf, inventory: false),
      ]) {
        final files = await service.build(
          options,
          many,
          l,
          'es',
          pdfFonts: fonts,
        );
        expect(ascii.decode(files.single.bytes.sublist(0, 4)), '%PDF');
      }
    });
  });
}
