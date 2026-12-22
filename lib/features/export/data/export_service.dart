import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

import '../../../l10n/generated/app_localizations.dart';
import '../../inventory/data/datasources/category_local_datasource.dart';
import '../../inventory/data/datasources/product_local_datasource.dart';
import '../../inventory/data/repositories/category_repository_impl.dart';
import '../../inventory/data/repositories/product_repository_impl.dart';
import '../../inventory/domain/product.dart';
import '../../packs/data/datasources/pack_local_datasource.dart';
import '../../packs/data/repositories/pack_repository_impl.dart';
import '../../packs/domain/pack.dart';
import '../../sales/data/datasources/sale_local_datasource.dart';
import '../../sales/data/repositories/sale_repository_imp.dart';
import '../../sales/domain/sale.dart';
import '../domain/export_options.dart';
import '../domain/export_period.dart';
import '../domain/export_table.dart';
import '../domain/inventory_export_table.dart';
import '../domain/packs_export_table.dart';
import '../domain/report_summary.dart';
import '../domain/sales_export_tables.dart';
import '../domain/simulator_sheet.dart';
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
    this.packs = const [],
  });
  final List<Sale> sales;
  final List<Product> products;
  final Map<int, String> categoryNames;

  /// Packs activos (pegatinas, EXP-013, e inventario, EXP-003).
  final List<Pack> packs;
}

/// El periodo no tiene tickets que exportar (EXP-012).
class NoTicketsException implements Exception {
  const NoTicketsException();
}

/// Exportación de ventas e inventario (EXP-002…EXP-006). Solo lee la BD,
/// salvo las pegatinas, que guardan el código que se les genere (EXP-013).
class ExportService {
  ExportService({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Lee la BD y genera los archivos (en memoria). [sales]: las ventas que
  /// la pantalla ya leyó para el resumen, para no leerlas dos veces.
  Future<List<ExportFile>> export(
    ExportOptions options,
    AppLocalizations l,
    String locale, {
    int? accent,
    List<Sale>? sales,
    bool saveCodes = true,
  }) async {
    var needProducts = !options.isTickets && options.inventory;
    // En Excel y CSV, cada línea vendida lleva su categoría (EXP-002), también
    // la de los productos ya borrados
    final lineCategories =
        !options.isTickets &&
        options.sales &&
        options.format != ExportFormat.pdf;
    needProducts |= lineCategories;
    final data = ExportData(
      sales: !options.needsSales
          ? const []
          : sales ?? await SaleRepositoryImpl(SaleLocalDatasource()).getSales(),
      // Con «Incluir desactivados» también los borrados (EXP-003)
      products: needProducts
          ? await ProductRepositoryImpl(ProductLocalDatasource()).getProducts(
              includeInactive: options.includeInactive || lineCategories,
            )
          : const [],
      categoryNames: needProducts
          ? {
              for (final c in await CategoryRepositoryImpl(
                CategoryLocalDatasource(),
              ).getCategories())
                c.id: c.name,
            }
          : const {},
      packs: !options.isTickets && options.inventory
          ? await PackRepositoryImpl(PackLocalDatasource()).getPacks()
          : const [],
    );
    final fonts = options.format == ExportFormat.pdf || options.isTickets
        ? (
            pw.Font.ttf(
              await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
            ),
            pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf')),
          )
        : null;
    return build(options, data, l, locale, pdfFonts: fonts, accent: accent);
  }

  /// Genera los archivos a partir de datos ya leídos (testeable).
  Future<List<ExportFile>> build(
    ExportOptions options,
    ExportData data,
    AppLocalizations l,
    String locale, {
    (pw.Font, pw.Font)? pdfFonts,
    int? accent,
  }) async {
    if (options.isTickets || options.isLabels || !options.hasContent) {
      return const [];
    }
    return _buildTables(
      options,
      data,
      l,
      locale,
      pdfFonts: pdfFonts,
      accent: accent,
    );
  }

  Future<List<ExportFile>> _buildTables(
    ExportOptions options,
    ExportData data,
    AppLocalizations l,
    String locale, {
    (pw.Font, pw.Font)? pdfFonts,
    int? accent,
  }) async {
    final now = _clock();
    final selection = options.sales
        ? SalesSelection.from(data.sales, options, now)
        : null;
    final salesTables = selection == null
        ? const <ExportTable>[]
        : SalesExportTables.build(
            selection,
            l,
            categories: {
              for (final p in data.products)
                if (p.id != null) p.id!: ?data.categoryNames[p.categoryId],
            },
          );
    final inventory = options.inventory
        ? InventoryExportTable.build(
            data.products,
            data.categoryNames,
            l,
            includeInactive: options.includeInactive,
            packs: data.packs,
          )
        : null;
    final tables = [
      ...salesTables,
      ?inventory,
      if (inventory != null && data.packs.isNotEmpty)
        PacksExportTable.build(data.packs, l),
    ];
    final tag = fileTag(options, l, now);

    switch (options.format) {
      case ExportFormat.xlsx:
        final card = selection == null
            ? 0.0
            : PaymentMethod.totalsOf(selection.sales)[PaymentMethod.card]!;
        return [
          ExportFile(
            fileName(options, l, tag),
            XlsxWriter.write(
              tables,
              locale: locale,
              sheets: [
                if (inventory != null)
                  SimulatorSheet.build(
                    data.products,
                    inventory,
                    l,
                    includeInactive: options.includeInactive,
                    packs: data.packs,
                    a: SimulatorAssumptions(
                      cardShare: selection == null || selection.total <= 0
                          ? 0
                          : (card / selection.total * 100).round() / 100,
                    ),
                  ),
              ],
            ),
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
        final listed = options.ticketList && selection != null;
        var period = describePeriod(options.period, l, locale);
        final report = PdfReport(
          summary: ReportSummary.from(
            options: options,
            now: now,
            all: options.sales ? data.sales : null,
            products: options.inventory ? data.products : null,
            packs: data.packs,
          ),
          subtitle: options.sales ? l.exportPdfPeriod(period) : null,
          created: l.exportPdfCreated(_dateTime(now)),
          hiddenNote: selection == null || selection.hiddenExcluded == 0
              ? null
              : l.exportHiddenExcluded(selection.hiddenExcluded),
          tickets: listed ? salesTables[1] : null,
          lines: listed ? salesTables[2] : null,
        );
        final (regular, bold) = pdfFonts!;
        Future<Uint8List>? full;
        final bytes =
            await (full ??
                PdfWriter.write(
                  report,
                  l: l,
                  locale: locale,
                  regular: regular,
                  bold: bold,
                ));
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

  /// Parte del nombre que dice el periodo; solo inventario → la fecha de hoy;
  /// «todo» lleva además la fecha, para distinguir un archivo de otro.
  static String fileTag(ExportOptions o, AppLocalizations l, DateTime now) {
    final today = '${now.year}-${_two(now.month)}-${_two(now.day)}';
    if (!o.needsSales) return today;
    final tag = o.period.fileTag(now, allTag: l.exportFileAll);
    return o.period.kind == ExportPeriodKind.all ? '${tag}_$today' : tag;
  }

  /// `KeepInventory_tickets_<periodo>.pdf` (EXP-012).
  static String ticketsFileName(
    ExportOptions o,
    AppLocalizations l,
    DateTime now,
  ) => 'KeepInventory_${l.exportFileTickets}_${fileTag(o, l, now)}.pdf';

  /// Nombre del PDF de pegatinas (EXP-013), con la fecha del día.
  static String labelsFileName(AppLocalizations l, DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'KeepInventory_${l.exportFileLabels}_'
        '${now.year}-${two(now.month)}-${two(now.day)}.pdf';
  }

  /// Los nombres de los archivos que saldrán, sin generarlos (vista previa).
  static List<String> plannedFiles(
    ExportOptions o,
    AppLocalizations l,
    DateTime now, {
    bool hasPacks = false,
  }) {
    if (o.isTickets) return [ticketsFileName(o, l, now)];
    if (!o.hasContent) return const [];
    if (o.isLabels) return [labelsFileName(l, now)];
    final tag = fileTag(o, l, now);
    if (o.format != ExportFormat.csv) return [fileName(o, l, tag)];
    return [
      for (final id in [
        if (o.sales) ...[
          l.exportSheetSummary,
          l.exportSheetTickets,
          l.exportSheetLines,
        ],
        if (o.inventory) l.exportSheetInventory,
        if (o.inventory && hasPacks) l.exportSheetPacks,
      ])
        'KeepInventory_${safeFileName(id.toLowerCase())}_$tag.csv',
    ];
  }

  /// Hojas (Excel) o apartados (PDF) del archivo de datos.
  static List<String> plannedParts(
    ExportOptions o,
    AppLocalizations l, {
    bool hasPacks = false,
  }) {
    if (o.isTickets || o.isLabels || o.format == ExportFormat.csv) {
      return const [];
    }
    final pdf = o.format == ExportFormat.pdf;
    return [
      if (o.sales) ...[
        l.exportSheetSummary,
        if (!pdf || o.ticketList) l.exportSheetTickets,
        if (!pdf) l.exportSheetLines,
      ],
      if (o.inventory) ...[
        l.exportSheetInventory,
        if (hasPacks) l.exportSheetPacks,
        if (!pdf) l.exportSheetSimulator,
      ],
    ];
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
    ExportPeriodKind.thisWeek => l.exportPeriodThisWeek,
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
