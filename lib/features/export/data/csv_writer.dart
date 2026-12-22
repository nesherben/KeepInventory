import 'dart:convert';

import '../../../core/utils/app_numbers.dart';
import '../domain/export_table.dart';

/// CSV de una tabla (EXP-005): UTF-8 con BOM; en español `;` y coma
/// decimal (como espera Excel en español), en otro idioma `,` y punto. Sin
/// fórmulas (cada celda lleva su resultado) y sin fila de totales, que al
/// importarlo contaría como una venta o un producto más.
class CsvWriter {
  const CsvWriter._();

  static List<int> write(ExportTable table, {required String locale}) {
    final spanish = locale.toLowerCase().startsWith('es');
    final separator = spanish ? ';' : ',';
    final buffer = StringBuffer('\uFEFF');

    void writeRow(List<Object?> values) {
      buffer.write(
        [
          for (var i = 0; i < table.columns.length; i++)
            _escape(
              _format(
                i < values.length ? Formula.plain(values[i]) : null,
                table.columns[i].type,
                locale,
                spanish,
              ),
              separator,
            ),
        ].join(separator),
      );
      buffer.write('\r\n');
    }

    writeRow([for (final c in table.columns) c.header]);
    table.rows.forEach(writeRow);
    return utf8.encode(buffer.toString());
  }

  static String _format(
    Object? value,
    ExportCellType type,
    String locale,
    bool spanish,
  ) {
    if (value == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    if (value is DateTime) {
      if (type == ExportCellType.time) {
        return '${two(value.hour)}:${two(value.minute)}';
      }
      return spanish
          ? '${two(value.day)}/${two(value.month)}/${value.year}'
          : '${value.year}-${two(value.month)}-${two(value.day)}';
    }
    if (value is num && type == ExportCellType.percent) {
      return '${AppNumbers.input(value * 100, locale: locale)}%';
    }
    // Importe como número (sin «€») para poder operar con él
    if (value is num && type == ExportCellType.money) {
      return AppNumbers.input(value.toDouble(), locale: locale);
    }
    final text = value.toString();
    // Que Excel no ejecute como fórmula un nombre que empiece así al abrirlo
    if (value is String && text.startsWith(RegExp(r'[=+\-@\t\r]'))) {
      return "'$text";
    }
    return text;
  }

  /// Entre comillas solo si hace falta; las comillas internas se duplican.
  static String _escape(String text, String separator) {
    final needsQuotes =
        text.contains(separator) ||
        text.contains('"') ||
        text.contains('\n') ||
        text.contains('\r');
    if (!needsQuotes) return text;
    return '"${text.replaceAll('"', '""')}"';
  }
}
