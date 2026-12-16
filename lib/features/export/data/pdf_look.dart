import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Aspecto del informe PDF básico; sobrio y legible en blanco y negro.
class PdfLook {
  const PdfLook();

  PdfColor get ink => PdfColor.fromInt(0xFF1F2933);
  PdfColor get muted => PdfColor.fromInt(0xFF5F6673);
  PdfColor get accent => PdfColor.fromInt(0xFF0F766E);
  PdfColor get line => PdfColor.fromInt(0xFFD1D5DB);
  PdfColor get zebra => PdfColor.fromInt(0xFFF7F9F9);
  PdfColor get tableHeaderFill => PdfColor.fromInt(0xFFE6F2F0);
  PdfColor get tableHeaderText => ink;

  /// Fondo de la fila de cada ticket.
  PdfColor get groupFill => tableHeaderFill;

  pw.Widget header(String title, String? subtitle, String created) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 20,
          fontWeight: pw.FontWeight.bold,
          color: accent,
        ),
      ),
      pw.SizedBox(height: 4),
      if (subtitle != null)
        pw.Text(subtitle, style: pw.TextStyle(fontSize: 11, color: ink)),
      pw.Text(created, style: pw.TextStyle(fontSize: 9, color: muted)),
      pw.SizedBox(height: 8),
      pw.Divider(color: line, thickness: 0.8),
    ],
  );

  pw.Widget footer(String pageText) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 12),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'KeepInventory',
          style: pw.TextStyle(fontSize: 8, color: muted),
        ),
        pw.Text(pageText, style: pw.TextStyle(fontSize: 8, color: muted)),
      ],
    ),
  );

  pw.Widget sectionTitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: accent,
      ),
    ),
  );

  pw.Widget _box(pw.Widget child) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: line, width: 0.8),
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: child,
  );

  /// Fila de cifras con su nombre.
  pw.Widget kpis(List<(String, String)> items) => pw.Row(
    children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) pw.SizedBox(width: 8),
        pw.Expanded(
          child: _box(
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  items[i].$1,
                  style: pw.TextStyle(fontSize: 9, color: muted),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  items[i].$2,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}
