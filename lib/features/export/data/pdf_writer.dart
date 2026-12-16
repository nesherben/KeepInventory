import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/app_numbers.dart';
import '../domain/export_table.dart';

/// Cifra destacada de la cabecera del informe («Ventas 1.234,50 €»).
class PdfKpi {
  const PdfKpi(this.label, this.value);
  final String label;
  final String value;
}

/// Datos del informe PDF (EXP-005).
class PdfReport {
  const PdfReport({
    required this.title,
    required this.subtitle,
    required this.created,
    required this.kpis,
    this.summary,
    this.tickets,
    this.lines,
    this.inventory,
    this.ticketsTitle,
    this.emptySalesText,
    required this.pageLabel,
  });

  final String title;

  /// «Periodo: Este mes».
  final String? subtitle;

  /// «Creado el 16/12/2026 14:05».
  final String created;
  final List<PdfKpi> kpis;
  final ExportTable? summary;

  /// Tickets y sus líneas: se pintan juntos, cada ticket con lo que llevó.
  final ExportTable? tickets;
  final ExportTable? lines;
  final ExportTable? inventory;
  final String? ticketsTitle;

  /// Texto si se exportan ventas pero no hay ninguna en el periodo.
  final String? emptySalesText;

  /// «Página 1 de 3».
  final String Function(int page, int total) pageLabel;
}

/// Informe A4 para leer o imprimir: cabecera con cifras clave, resumen,
/// tickets con sus líneas e inventario, con pie de página numerado.
class PdfWriter {
  const PdfWriter._();

  static final _ink = PdfColor.fromInt(0xFF1F2933);
  static final _muted = PdfColor.fromInt(0xFF6B7280);
  static final _accent = PdfColor.fromInt(0xFF0F766E);
  static final _headerFill = PdfColor.fromInt(0xFFE6F2F0);
  static final _zebra = PdfColor.fromInt(0xFFF7F9F9);
  static final _line = PdfColor.fromInt(0xFFD1D5DB);

  static Future<Uint8List> write(
    PdfReport report, {
    required String locale,
    required pw.Font regular,
    required pw.Font bold,
  }) {
    final doc = pw.Document(
      title: report.title,
      creator: 'KeepInventory',
      // Sin cursiva propia: Roboto normal también para ella (euro y tildes)
      theme: pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        italic: regular,
        boldItalic: bold,
      ),
    );
    String fmt(Object? v, ExportCellType type) => _format(v, type, locale);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 40),
        maxPages: 1000,
        footer: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'KeepInventory',
                style: pw.TextStyle(fontSize: 8, color: _muted),
              ),
              pw.Text(
                report.pageLabel(ctx.pageNumber, ctx.pagesCount),
                style: pw.TextStyle(fontSize: 8, color: _muted),
              ),
            ],
          ),
        ),
        build: (ctx) => [
          _header(report),
          if (report.kpis.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _kpis(report.kpis),
          ],
          if (report.emptySalesText != null) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              report.emptySalesText!,
              style: pw.TextStyle(color: _muted, fontSize: 11),
            ),
          ],
          if (report.summary != null && report.summary!.rows.isNotEmpty) ...[
            _sectionTitle(report.summary!.title),
            _table(report.summary!, fmt),
            if (report.summary!.note != null)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 6),
                child: pw.Text(
                  report.summary!.note!,
                  style: pw.TextStyle(
                    fontSize: 8,
                    color: _muted,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ),
          ],
          if (report.tickets != null && report.tickets!.rows.isNotEmpty) ...[
            _sectionTitle(report.ticketsTitle ?? report.tickets!.title),
            _ticketsTable(report.tickets!, report.lines, fmt),
          ],
          if (report.inventory != null) ...[
            _sectionTitle(report.inventory!.title),
            _table(report.inventory!, fmt),
          ],
        ],
      ),
    );
    return doc.save();
  }

  // ------------------------------------------------------------- bloques

  static pw.Widget _header(PdfReport r) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        r.title,
        style: pw.TextStyle(
          fontSize: 20,
          fontWeight: pw.FontWeight.bold,
          color: _accent,
        ),
      ),
      pw.SizedBox(height: 4),
      if (r.subtitle != null)
        pw.Text(r.subtitle!, style: pw.TextStyle(fontSize: 11, color: _ink)),
      pw.Text(r.created, style: pw.TextStyle(fontSize: 9, color: _muted)),
      pw.SizedBox(height: 8),
      pw.Divider(color: _line, thickness: 0.8),
    ],
  );

  static pw.Widget _kpis(List<PdfKpi> kpis) => pw.Row(
    children: [
      for (var i = 0; i < kpis.length; i++) ...[
        if (i > 0) pw.SizedBox(width: 8),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _line, width: 0.8),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  kpis[i].label,
                  style: pw.TextStyle(fontSize: 8, color: _muted),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  kpis[i].value,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  static pw.Widget _sectionTitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: _accent,
      ),
    ),
  );

  static bool _numeric(ExportCellType t) =>
      t == ExportCellType.money || t == ExportCellType.integer;

  static pw.Widget _cell(
    String text, {
    bool bold = false,
    bool right = false,
    PdfColor? color,
    double size = 8.5,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3.5),
    child: pw.Text(
      text,
      textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
      style: pw.TextStyle(
        fontSize: size,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        color: color ?? _ink,
      ),
    ),
  );

  /// Tabla genérica con cabecera, filas alternas y fila de totales.
  static pw.Widget _table(
    ExportTable t,
    String Function(Object?, ExportCellType) fmt,
  ) {
    return pw.Table(
      columnWidths: {
        for (var i = 0; i < t.columns.length; i++)
          i: pw.FlexColumnWidth(t.columns[i].width),
      },
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: _line, width: 0.4),
        bottom: pw.BorderSide(color: _line, width: 0.6),
      ),
      children: [
        pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(color: _headerFill),
          children: [
            for (final c in t.columns)
              _cell(c.header, bold: true, right: _numeric(c.type)),
          ],
        ),
        for (var r = 0; r < t.rows.length; r++)
          pw.TableRow(
            decoration: r.isOdd ? pw.BoxDecoration(color: _zebra) : null,
            children: [
              for (var c = 0; c < t.columns.length; c++)
                _cell(
                  fmt(
                    c < t.rows[r].length ? t.rows[r][c] : null,
                    t.columns[c].type,
                  ),
                  right: _numeric(t.columns[c].type),
                ),
            ],
          ),
        if (t.totals != null)
          pw.TableRow(
            children: [
              for (var c = 0; c < t.columns.length; c++)
                _cell(
                  fmt(
                    c < t.totals!.length ? t.totals![c] : null,
                    t.columns[c].type,
                  ),
                  bold: true,
                  right: _numeric(t.columns[c].type),
                ),
            ],
          ),
      ],
    );
  }

  /// Cada ticket como una fila destacada seguida de sus líneas.
  /// Columnas de [tickets]: nº, fecha, hora, feria, pago, total, devuelto,
  /// oculto. De [lines]: nº, fecha, tipo, nombre, combo, cantidad, precio
  /// unidad, precio original, importe.
  static pw.Widget _ticketsTable(
    ExportTable tickets,
    ExportTable? lines,
    String Function(Object?, ExportCellType) fmt,
  ) {
    final byTicket = <Object?, List<List<Object?>>>{};
    for (final l in lines?.rows ?? const <List<Object?>>[]) {
      byTicket.putIfAbsent(l[0], () => []).add(l);
    }
    final rows = <pw.TableRow>[];
    for (final t in tickets.rows) {
      final parts = [
        '#${t[0]}',
        '${fmt(t[1], ExportCellType.date)} ${fmt(t[2], ExportCellType.time)}',
        if (t[3] != null) t[3].toString(),
        t[4].toString(),
        if (t[7] != null) tickets.columns[7].header,
      ];
      final refunded = t[6] == null
          ? ''
          : ' (${tickets.columns[6].header} ${fmt(t[6], ExportCellType.money)})';
      rows.add(
        pw.TableRow(
          decoration: pw.BoxDecoration(color: _headerFill),
          children: [
            _cell(parts.join(' · '), bold: true),
            _cell(''),
            _cell(''),
            _cell(
              '${fmt(t[5], ExportCellType.money)}$refunded',
              bold: true,
              right: true,
            ),
          ],
        ),
      );
      for (final l in byTicket[t[0]] ?? const <List<Object?>>[]) {
        final combo = l[4] == null ? '' : ' · ${l[4]}';
        rows.add(
          pw.TableRow(
            children: [
              _cell('   ${l[3]}$combo', color: _ink),
              _cell(fmt(l[5], ExportCellType.integer), right: true),
              _cell(fmt(l[6], ExportCellType.money), right: true),
              _cell(fmt(l[8], ExportCellType.money), right: true),
            ],
          ),
        );
      }
    }
    final head = lines?.columns;
    return pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(30),
        1: pw.FlexColumnWidth(6),
        2: pw.FlexColumnWidth(10),
        3: pw.FlexColumnWidth(12),
      },
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: _line, width: 0.4),
      ),
      children: [
        pw.TableRow(
          repeat: true,
          children: [
            _cell(head?[3].header ?? '', bold: true, color: _muted),
            _cell(
              head?[5].header ?? '',
              bold: true,
              right: true,
              color: _muted,
            ),
            _cell(
              head?[6].header ?? '',
              bold: true,
              right: true,
              color: _muted,
            ),
            _cell(
              head?[8].header ?? '',
              bold: true,
              right: true,
              color: _muted,
            ),
          ],
        ),
        ...rows,
      ],
    );
  }

  static String _format(Object? value, ExportCellType type, String locale) {
    if (value == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    if (value is DateTime) {
      return type == ExportCellType.time
          ? '${two(value.hour)}:${two(value.minute)}'
          : '${two(value.day)}/${two(value.month)}/${value.year}';
    }
    if (value is num && type == ExportCellType.money) {
      return AppNumbers.money(value.toDouble(), locale: locale);
    }
    return value.toString();
  }
}
