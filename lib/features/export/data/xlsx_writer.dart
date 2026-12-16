import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../domain/export_table.dart';

/// Libro de Excel (.xlsx) hecho a mano (EXP-004): un zip con el XML mínimo
/// de SpreadsheetML. Una hoja por tabla, cabecera en negrita con fondo, fija
/// y con filtros, anchos de columna, importes como números con formato de
/// euros y fechas como fechas. Sin dependencias más allá de `archive`.
class XlsxWriter {
  const XlsxWriter._();

  // Índices de `cellXfs` en styles.xml
  static const _sHeader = 1;
  static const _sMoney = 2;
  static const _sDate = 3;
  static const _sTime = 4;
  static const _sInteger = 5;
  static const _sBoldText = 6;
  static const _sBoldMoney = 7;
  static const _sBoldInteger = 8;
  static const _sNote = 9;

  static Uint8List write(List<ExportTable> tables, {required String locale}) {
    final names = _sheetNames(tables);
    final archive = Archive();
    void add(String path, String xml) =>
        archive.addFile(ArchiveFile.bytes(path, utf8.encode(xml)));

    add('[Content_Types].xml', _contentTypes(tables.length));
    add('_rels/.rels', _rootRels);
    add('docProps/app.xml', _appXml);
    add('xl/workbook.xml', _workbook(tables, names));
    add('xl/_rels/workbook.xml.rels', _workbookRels(tables.length));
    add('xl/styles.xml', _styles(locale));
    for (var i = 0; i < tables.length; i++) {
      add('xl/worksheets/sheet${i + 1}.xml', _sheet(tables[i]));
    }
    return ZipEncoder().encodeBytes(archive);
  }

  // ----------------------------------------------------------------- partes

  static String _contentTypes(int sheets) {
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
      '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>',
    );
    for (var i = 1; i <= sheets; i++) {
      b.write(
        '<Override PartName="/xl/worksheets/sheet$i.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
      );
    }
    b.write('</Types>');
    return b.toString();
  }

  static const _rootRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>'
      '</Relationships>';

  static const _appXml =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties">'
      '<Application>KeepInventory</Application></Properties>';

  static String _workbook(List<ExportTable> tables, List<String> names) {
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<bookViews><workbookView/></bookViews><sheets>',
    );
    for (var i = 0; i < tables.length; i++) {
      b.write(
        '<sheet name="${_escape(names[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>',
      );
    }
    b.write('</sheets><definedNames>');
    // Rango del filtro de cada hoja (Excel lo guarda así)
    for (var i = 0; i < tables.length; i++) {
      final quoted = "'${names[i].replaceAll("'", "''")}'";
      final ref = _filterRef(tables[i]).split(':');
      b.write(
        '<definedName name="_xlnm._FilterDatabase" localSheetId="$i" hidden="1">'
        '${_escape(quoted)}!${_absolute(ref[0])}:${_absolute(ref[1])}'
        '</definedName>',
      );
    }
    b.write('</definedNames></workbook>');
    return b.toString();
  }

  static String _workbookRels(int sheets) {
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
    );
    for (var i = 1; i <= sheets; i++) {
      b.write(
        '<Relationship Id="rId$i" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$i.xml"/>',
      );
    }
    b.write(
      '<Relationship Id="rId${sheets + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '</Relationships>',
    );
    return b.toString();
  }

  static String _styles(String locale) {
    final spanish = locale.toLowerCase().startsWith('es');
    final dateFormat = spanish ? 'dd/mm/yyyy' : 'yyyy-mm-dd';
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<numFmts count="3">'
        '<numFmt numFmtId="164" formatCode="#,##0.00\\ &quot;€&quot;"/>'
        '<numFmt numFmtId="165" formatCode="$dateFormat"/>'
        '<numFmt numFmtId="166" formatCode="hh:mm"/>'
        '</numFmts>'
        '<fonts count="3">'
        '<font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><name val="Calibri"/></font>'
        '<font><i/><sz val="10"/><color rgb="FF6B7280"/><name val="Calibri"/></font>'
        '</fonts>'
        '<fills count="3">'
        '<fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill>'
        '<fill><patternFill patternType="solid"><fgColor rgb="FFE6F2F0"/><bgColor indexed="64"/></patternFill></fill>'
        '</fills>'
        '<borders count="3">'
        '<border><left/><right/><top/><bottom/><diagonal/></border>'
        '<border><left/><right/><top/><bottom style="thin"><color rgb="FF9CA3AF"/></bottom><diagonal/></border>'
        '<border><left/><right/><top style="thin"><color rgb="FF9CA3AF"/></top><bottom/><diagonal/></border>'
        '</borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="10">'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"><alignment vertical="center" wrapText="1"/></xf>'
        '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"><alignment horizontal="left"/></xf>'
        '<xf numFmtId="166" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"><alignment horizontal="left"/></xf>'
        '<xf numFmtId="1" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="0" fontId="1" fillId="0" borderId="2" xfId="0" applyFont="1" applyBorder="1"/>'
        '<xf numFmtId="164" fontId="1" fillId="0" borderId="2" xfId="0" applyFont="1" applyBorder="1" applyNumberFormat="1"/>'
        '<xf numFmtId="1" fontId="1" fillId="0" borderId="2" xfId="0" applyFont="1" applyBorder="1" applyNumberFormat="1"/>'
        '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
        '</cellXfs>'
        '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
        '</styleSheet>';
  }

  static String _sheet(ExportTable table) {
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      // Cabecera fija al desplazar
      '<sheetViews><sheetView workbookViewId="0">'
      '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
      '<selection pane="bottomLeft" activeCell="A2" sqref="A2"/>'
      '</sheetView></sheetViews>'
      '<sheetFormatPr defaultRowHeight="15"/><cols>',
    );
    for (var c = 0; c < table.columns.length; c++) {
      b.write(
        '<col min="${c + 1}" max="${c + 1}" '
        'width="${table.columns[c].width + 2}" customWidth="1"/>',
      );
    }
    b.write('</cols><sheetData>');

    var row = 1;
    b.write('<row r="$row" ht="20" customHeight="1">');
    for (var c = 0; c < table.columns.length; c++) {
      b.write(_text(_ref(c, row), table.columns[c].header, _sHeader));
    }
    b.write('</row>');

    for (final values in table.rows) {
      row++;
      b.write('<row r="$row">');
      for (var c = 0; c < table.columns.length; c++) {
        final value = c < values.length ? values[c] : null;
        b.write(_cell(_ref(c, row), value, table.columns[c].type, false));
      }
      b.write('</row>');
    }
    if (table.totals != null) {
      row++;
      b.write('<row r="$row">');
      for (var c = 0; c < table.columns.length; c++) {
        final value = c < table.totals!.length ? table.totals![c] : null;
        b.write(_cell(_ref(c, row), value, table.columns[c].type, true));
      }
      b.write('</row>');
    }
    if (table.note != null) {
      row += 2;
      b.write(
        '<row r="$row">${_text(_ref(0, row), table.note!, _sNote)}</row>',
      );
    }
    b.write('</sheetData>');
    b.write('<autoFilter ref="${_filterRef(table)}"/>');
    b.write('</worksheet>');
    return b.toString();
  }

  // ----------------------------------------------------------------- celdas

  static String _cell(
    String ref,
    Object? value,
    ExportCellType type,
    bool bold,
  ) {
    if (value == null) {
      // Celda vacía con borde en la fila de totales
      return bold ? '<c r="$ref" s="$_sBoldText"/>' : '';
    }
    if (value is String) {
      return _text(ref, value, bold ? _sBoldText : 0);
    }
    if (value is DateTime) {
      final style = type == ExportCellType.time ? _sTime : _sDate;
      final serial = type == ExportCellType.time
          ? _serial(value)
          : _serial(DateTime(value.year, value.month, value.day));
      return '<c r="$ref" s="$style"><v>$serial</v></c>';
    }
    if (value is num) {
      final style = switch (type) {
        ExportCellType.money => bold ? _sBoldMoney : _sMoney,
        ExportCellType.integer => bold ? _sBoldInteger : _sInteger,
        _ => bold ? _sBoldText : 0,
      };
      // Redondeo a céntimos para no arrastrar 0.30000000000000004
      final number = type == ExportCellType.money
          ? (value * 100).round() / 100
          : value;
      return '<c r="$ref" s="$style"><v>$number</v></c>';
    }
    return _text(ref, value.toString(), bold ? _sBoldText : 0);
  }

  static String _text(String ref, String text, int style) =>
      '<c r="$ref" t="inlineStr"${style == 0 ? '' : ' s="$style"'}>'
      '<is><t xml:space="preserve">${_escape(text)}</t></is></c>';

  /// Días desde el 30/12/1899 (el «cero» de Excel), con la hora en fracción.
  static double _serial(DateTime d) {
    final utc = DateTime.utc(
      d.year,
      d.month,
      d.day,
      d.hour,
      d.minute,
      d.second,
    );
    return utc.difference(DateTime.utc(1899, 12, 30)).inSeconds / 86400;
  }

  static String _ref(int column, int row) => '${_columnName(column)}$row';

  static String _columnName(int index) {
    var n = index + 1;
    var name = '';
    while (n > 0) {
      final rem = (n - 1) % 26;
      name = String.fromCharCode(65 + rem) + name;
      n = (n - 1) ~/ 26;
    }
    return name;
  }

  static String _filterRef(ExportTable t) {
    final lastRow = 1 + t.rows.length;
    return 'A1:${_columnName(t.columns.length - 1)}${lastRow < 2 ? 2 : lastRow}';
  }

  static String _absolute(String ref) {
    final m = RegExp(r'^([A-Z]+)(\d+)$').firstMatch(ref)!;
    return '\$${m[1]}\$${m[2]}';
  }

  /// Nombres de hoja válidos (≤ 31 caracteres, sin `[]:*?/\`) y únicos.
  static List<String> _sheetNames(List<ExportTable> tables) {
    final used = <String>{};
    return [
      for (final t in tables)
        () {
          var base = t.title.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
          if (base.isEmpty) base = 'Hoja';
          if (base.length > 28) base = base.substring(0, 28);
          var name = base;
          var n = 2;
          while (!used.add(name.toLowerCase())) {
            name = '$base ${n++}';
          }
          return name;
        }(),
    ];
  }

  /// Escapa el XML y quita los caracteres de control no permitidos.
  static String _escape(String text) => text
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}
