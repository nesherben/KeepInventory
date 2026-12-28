import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/app_numbers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/export_table.dart';
import '../domain/report_summary.dart';
import 'pdf_look.dart';

/// Datos del informe PDF (EXP-007).
class PdfReport {
  const PdfReport({
    required this.summary,
    required this.created,
    this.subtitle,
    this.hiddenNote,
    this.tickets,
    this.lines,
  });

  final ReportSummary summary;

  /// «Periodo: Este mes».
  final String? subtitle;

  /// «Creado el 16/12/2026 14:05».
  final String created;

  /// «2 tickets ocultos no incluidos».
  final String? hiddenNote;

  /// Lista de tickets con sus líneas; solo si se pidió.
  final ExportTable? tickets;
  final ExportTable? lines;
}

/// Informe A4 básico (EXP-010): las cifras del periodo, las ventas por feria
/// o día y las unidades en stock. Se lee en blanco y negro.
class PdfWriter {
  const PdfWriter._();

  static Future<Uint8List> write(
    PdfReport report, {
    required AppLocalizations l,
    required String locale,
    required pw.Font regular,
    required pw.Font bold,
  }) {
    const look = PdfLook();
    final kit = PdfKit(look, locale);
    final sales = report.summary.sales;
    final stock = report.summary.stock;
    pw.Widget note(String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Text(text, style: pw.TextStyle(fontSize: 9, color: look.muted)),
    );
    return PdfKit.document(
      l,
      look,
      regular: regular,
      bold: bold,
      build: () => [
        look.header(l.exportPdfTitle, report.subtitle, report.created),
        if (sales != null && sales.tickets == 0) note(l.exportPdfNoSales),
        if (sales != null && sales.tickets > 0) ...[
          pw.SizedBox(height: 14),
          look.kpis([
            (l.pdfCash, kit.money(sales.income)),
            (l.exportColTickets, '${sales.tickets}'),
            (l.exportPdfTicketAvg, kit.money(sales.avgTicket)),
            (l.pdfNetProfit, kit.money(sales.profit)),
          ]),
          if (sales.productsWithoutCost > 0)
            note(l.pdfNoCost(sales.productsWithoutCost)),
        ],
        if (sales != null && report.hiddenNote != null)
          note(report.hiddenNote!),
        if (sales != null && sales.groups.isNotEmpty) ...[
          look.sectionTitle(l.pdfDetailGroups),
          kit.table(
            ExportTable(
              title: l.pdfDetailGroups,
              fileId: '',
              columns: [
                ExportColumn(l.exportColGroup, ExportCellType.text, width: 30),
                ExportColumn(
                  l.exportColTickets,
                  ExportCellType.integer,
                  width: 10,
                ),
                ExportColumn(l.pdfCash, ExportCellType.money, width: 14),
                ExportColumn(
                  l.exportColProfit,
                  ExportCellType.money,
                  width: 14,
                ),
              ],
              rows: [
                for (final g in sales.groups)
                  [g.label, g.tickets, g.income, g.profit],
              ],
              totals: [
                l.exportTotalRow,
                sales.tickets,
                sales.income,
                sales.profit,
              ],
            ),
          ),
        ],
        if (stock != null && stock.products.isNotEmpty) ...[
          look.sectionTitle(l.pdfStockTitle),
          kit.table(
            ExportTable(
              title: l.pdfStockTitle,
              fileId: '',
              columns: [
                ExportColumn(l.exportColName, ExportCellType.text, width: 40),
                ExportColumn(
                  l.exportColUnits,
                  ExportCellType.integer,
                  width: 10,
                ),
                ExportColumn(l.exportColPrice, ExportCellType.money, width: 14),
              ],
              rows: [
                for (final p in stock.products) [p.name, p.stockLimit, p.price],
              ],
              totals: [l.exportTotalRow, stock.units, null],
            ),
          ),
        ],
        // Los packs, en su propia tabla: no son unidades de productos
        if (stock != null && stock.packs.isNotEmpty) ...[
          look.sectionTitle(l.pdfPacksStockTitle),
          kit.table(
            ExportTable(
              title: l.pdfPacksStockTitle,
              fileId: '',
              columns: [
                ExportColumn(l.exportColName, ExportCellType.text, width: 40),
                ExportColumn(
                  l.exportColUnits,
                  ExportCellType.integer,
                  width: 10,
                ),
                ExportColumn(l.exportColPrice, ExportCellType.money, width: 14),
              ],
              rows: [
                for (final p in stock.packs) [p.name, p.units, p.price],
              ],
              totals: [l.exportTotalRow, stock.packUnits, null],
            ),
          ),
        ],
      ],
    );
  }
}

/// Lo que comparten los informes: documento, formato y tablas.
class PdfKit {
  const PdfKit(this.look, this.locale);

  final PdfLook look;
  final String locale;

  String money(double v) => AppNumbers.money(v, locale: locale);
  String percent(double ratio) =>
      AppNumbers.percent(ratio * 100, locale: locale);

  /// A4 con pie numerado, partido en las páginas que haga falta.
  static Future<Uint8List> document(
    AppLocalizations l,
    PdfLook look, {
    required pw.Font regular,
    required pw.Font bold,
    required List<pw.Widget> Function() build,
  }) {
    final doc = pw.Document(
      title: l.exportPdfTitle,
      creator: 'KeepInventory',
      // Sin cursiva propia: Roboto normal también para ella (euro y tildes)
      theme: pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        italic: regular,
        boldItalic: bold,
      ),
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 40),
        maxPages: 1000,
        footer: (ctx) =>
            look.footer(l.exportPdfPage(ctx.pageNumber, ctx.pagesCount)),
        build: (ctx) => build(),
      ),
    );
    return doc.save();
  }

  static bool _numeric(ExportCellType t) =>
      t == ExportCellType.money ||
      t == ExportCellType.integer ||
      t == ExportCellType.percent;

  pw.Widget cell(
    String text, {
    bool bold = false,
    bool right = false,
    PdfColor? color,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3.5),
    child: pw.Text(
      text,
      textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
      style: pw.TextStyle(
        fontSize: 9,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        color: color ?? look.ink,
      ),
    ),
  );

  /// Tabla genérica con cabecera repetida, filas alternas y totales.
  pw.Widget table(ExportTable t) {
    pw.TableRow row(
      List<Object?> values, {
      bool bold = false,
      bool odd = false,
    }) => pw.TableRow(
      decoration: odd ? pw.BoxDecoration(color: look.zebra) : null,
      children: [
        for (var c = 0; c < t.columns.length; c++)
          cell(
            format(c < values.length ? values[c] : null, t.columns[c].type),
            bold: bold,
            right: _numeric(t.columns[c].type),
          ),
      ],
    );
    return pw.Table(
      columnWidths: {
        for (var i = 0; i < t.columns.length; i++)
          i: pw.FlexColumnWidth(t.columns[i].width),
      },
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: look.line, width: 0.4),
        bottom: pw.BorderSide(color: look.line, width: 0.6),
      ),
      children: [
        pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(color: look.tableHeaderFill),
          children: [
            for (final c in t.columns)
              cell(
                c.header,
                bold: true,
                right: _numeric(c.type),
                color: look.tableHeaderText,
              ),
          ],
        ),
        for (var r = 0; r < t.rows.length; r++) row(t.rows[r], odd: r.isOdd),
        if (t.totals != null) row(t.totals!, bold: true),
      ],
    );
  }

  String format(Object? cell, ExportCellType type) {
    final value = Formula.plain(cell);
    if (value == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    if (value is DateTime) {
      return type == ExportCellType.time
          ? '${two(value.hour)}:${two(value.minute)}'
          : '${two(value.day)}/${two(value.month)}/${value.year}';
    }
    if (value is num && type == ExportCellType.money) {
      return money(value.toDouble());
    }
    if (value is num && type == ExportCellType.percent) {
      return percent(value.toDouble());
    }
    return value.toString();
  }
}
