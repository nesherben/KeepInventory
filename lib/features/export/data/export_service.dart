import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/app_numbers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../inventory/data/datasources/category_local_datasource.dart';
import '../../inventory/data/datasources/product_local_datasource.dart';
import '../../inventory/data/repositories/category_repository_impl.dart';
import '../../inventory/data/repositories/product_repository_impl.dart';
import '../../inventory/domain/product.dart';
import '../../sales/data/datasources/sale_local_datasource.dart';
import '../../sales/data/repositories/sale_repository_imp.dart';
import '../../sales/domain/sale.dart';
import '../domain/export_options.dart';
import '../domain/export_period.dart';
import '../domain/export_table.dart';
import '../domain/inventory_export_table.dart';
import '../domain/sales_export_tables.dart';
import 'csv_writer.dart';
import 'pdf_writer.dart';
import 'xlsx_writer.dart';

/// Un archivo exportado, aún en memoria.
class ExportFile {
  const ExportFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

/// Datos que se exportan, ya leídos de la BD.
class ExportData {
  const ExportData({
    this.sales = const [],
    this.products = const [],
    this.categoryNames = const {},
  });
  final List<Sale> sales;
  final List<Product> products;
  final Map<int, String> categoryNames;
}

/// Exportación de ventas e inventario (EXP-002…EXP-006). Solo lee la BD.
class ExportService {
  ExportService({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Lee la BD y genera los archivos (en memoria).
  Future<List<ExportFile>> export(
    ExportOptions options,
    AppLocalizations l,
    String locale,
  ) async {
    final data = ExportData(
      sales: options.sales
          ? await SaleRepositoryImpl(SaleLocalDatasource()).getSales()
          : const [],
      products: options.inventory
          ? await ProductRepositoryImpl(ProductLocalDatasource()).getProducts()
          : const [],
      categoryNames: options.inventory
          ? {
              for (final c in await CategoryRepositoryImpl(
                CategoryLocalDatasource(),
              ).getCategories())
                c.id: c.name,
            }
          : const {},
    );
    final fonts = options.format == ExportFormat.pdf
        ? (
            pw.Font.ttf(
              await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
            ),
            pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf')),
          )
        : null;
    return build(options, data, l, locale, pdfFonts: fonts);
  }

  /// Genera los archivos a partir de datos ya leídos (testeable).
  Future<List<ExportFile>> build(
    ExportOptions options,
    ExportData data,
    AppLocalizations l,
    String locale, {
    (pw.Font, pw.Font)? pdfFonts,
  }) async {
    final now = _clock();
    final selection = options.sales
        ? SalesSelection.from(data.sales, options, now)
        : null;
    final salesTables = selection == null
        ? const <ExportTable>[]
        : SalesExportTables.build(selection, l);
    final inventory = options.inventory
        ? InventoryExportTable.build(data.products, data.categoryNames, l)
        : null;
    final tables = [...salesTables, ?inventory];
    final tag = fileTag(options, l, now);

    switch (options.format) {
      case ExportFormat.xlsx:
        return [
          ExportFile(
            fileName(options, l, tag),
            XlsxWriter.write(tables, locale: locale),
          ),
        ];
      case ExportFormat.csv:
        return [
          for (final t in tables)
            ExportFile(
              'KeepInventory_${safeFileName(t.fileId)}_$tag.csv',
              Uint8List.fromList(CsvWriter.write(t, locale: locale)),
            ),
        ];
      case ExportFormat.pdf:
        final kpis = <PdfKpi>[
          if (selection != null) ...[
            PdfKpi(
              l.exportSales,
              AppNumbers.money(selection.total, locale: locale),
            ),
            PdfKpi(l.exportColTickets, '${selection.sales.length}'),
            if (selection.sales.isNotEmpty)
              PdfKpi(
                l.exportPdfTicketAvg,
                AppNumbers.money(
                  selection.total / selection.sales.length,
                  locale: locale,
                ),
              ),
          ],
          if (options.inventory)
            PdfKpi(
              l.exportPdfStockValue,
              AppNumbers.money(
                data.products
                    .where((p) => p.isActive)
                    .fold<double>(0, (t, p) => t + p.price * p.units),
                locale: locale,
              ),
            ),
        ];
        final bytes = await PdfWriter.write(
          PdfReport(
            title: l.exportPdfTitle,
            subtitle: options.sales
                ? l.exportPdfPeriod(describePeriod(options.period, l, locale))
                : null,
            created: l.exportPdfCreated(_dateTime(now)),
            kpis: kpis,
            summary: selection == null ? null : salesTables[0],
            tickets: selection == null ? null : salesTables[1],
            lines: selection == null ? null : salesTables[2],
            ticketsTitle: l.exportSheetTickets,
            inventory: inventory,
            emptySalesText: selection != null && selection.sales.isEmpty
                ? l.exportPdfNoSales
                : null,
            pageLabel: (page, total) => l.exportPdfPage(page, total),
          ),
          locale: locale,
          regular: pdfFonts!.$1,
          bold: pdfFonts.$2,
        );
        return [ExportFile(fileName(options, l, tag), bytes)];
    }
  }

  /// Guarda los archivos en [dir] sin pisar ninguno (EXP-006) y devuelve
  /// sus rutas.
  Future<List<File>> save(List<ExportFile> files, Directory dir) async {
    await dir.create(recursive: true);
    final saved = <File>[];
    for (final f in files) {
      final name = uniqueName(
        f.name,
        (n) => File('${dir.path}/$n').existsSync(),
      );
      saved.add(
        await File('${dir.path}/$name').writeAsBytes(f.bytes, flush: true),
      );
    }
    return saved;
  }

  /// [name] si no existe; si no, con `_2`, `_3`… antes de la extensión.
  static String uniqueName(String name, bool Function(String) exists) {
    if (!exists(name)) return name;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    final ext = dot > 0 ? name.substring(dot) : '';
    var n = 2;
    while (exists('${base}_$n$ext')) {
      n++;
    }
    return '${base}_$n$ext';
  }

  /// Tipo MIME para abrir el archivo con otra app.
  static String mimeOf(String path) {
    final p = path.toLowerCase();
    if (p.endsWith('.xlsx')) {
      return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    }
    if (p.endsWith('.pdf')) return 'application/pdf';
    if (p.endsWith('.csv')) return 'text/csv';
    return '*/*';
  }

  /// Parte del nombre que dice el periodo; solo inventario → la fecha de hoy.
  static String fileTag(ExportOptions o, AppLocalizations l, DateTime now) {
    if (!o.sales) {
      return '${now.year}-${_two(now.month)}-${_two(now.day)}';
    }
    return o.period.fileTag(now, allTag: l.exportFileAll);
  }

  /// `KeepInventory_<ventas|inventario|datos>_<periodo>.<ext>` (EXP-006).
  static String fileName(ExportOptions o, AppLocalizations l, String tag) {
    final what = o.sales && o.inventory
        ? l.exportFileData
        : (o.sales ? l.exportFileSales : l.exportFileInventory);
    return 'KeepInventory_${what}_$tag.${o.format.extension}';
  }

  /// Nombre del periodo para leer («Este mes», «Feria: X», «Del … al …»).
  static String describePeriod(
    ExportPeriod p,
    AppLocalizations l,
    String locale,
  ) => switch (p.kind) {
    ExportPeriodKind.all => l.exportPeriodAll,
    ExportPeriodKind.thisMonth => l.exportPeriodThisMonth,
    ExportPeriodKind.lastMonth => l.exportPeriodLastMonth,
    ExportPeriodKind.thisYear => l.exportPeriodThisYear,
    ExportPeriodKind.fair => l.exportPeriodFairNamed(p.fairName!),
    ExportPeriodKind.day => l.exportPeriodDay(_date(p.start!)),
    ExportPeriodKind.range =>
      p.start == p.end
          ? l.exportPeriodDay(_date(p.start!))
          : l.exportPeriodRangeValue(_date(p.start!), _date(p.end!)),
  };

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _date(DateTime d) =>
      '${_two(d.day)}/${_two(d.month)}/${d.year}';
  static String _dateTime(DateTime d) =>
      '${_date(d)} ${_two(d.hour)}:${_two(d.minute)}';
}
