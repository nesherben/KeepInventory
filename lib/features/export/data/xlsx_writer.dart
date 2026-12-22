import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../domain/export_table.dart';

/// Libro de Excel (.xlsx) hecho a mano (EXP-004): un zip con el XML mínimo
/// de SpreadsheetML. Una hoja por tabla, cabecera en negrita con fondo, fija
/// y con filtros, anchos de columna, importes como números con formato de
/// euros, fechas como fechas y fórmulas con su resultado ya calculado. Las
/// hojas libres (simulador) van detrás de las tablas. Sin dependencias más
/// allá de `archive`. Los textos nunca se escriben como fórmula. Al imprimir,
/// A4 ajustado al ancho, con la cabecera en cada página.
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
  static const _sPercent = 10;
  static const _sBoldPercent = 11;
  static const _sInputMoney = 12;
  static const _sInputPercent = 13;
  static const _sInputInteger = 14;
  static const _sTitle = 15;
  static const _sSection = 16;
  static const _sHeaderRight = 17;
  static const _sId = 18;
  // Texto tras una columna de números: con sangría, para que no se toquen
  static const _sHeaderIndent = 19;
  static const _sIndent = 20;
  static const _sLabel = 0;

  static Uint8List write(
    List<ExportTable> tables, {
    required String locale,
    List<ExportSheet> sheets = const [],
  }) {
    final names = _sheetNames([
      for (final t in tables) t.title,
      for (final s in sheets) s.title,
    ]);
    final count = tables.length + sheets.length;
    final archive = Archive();
    void add(String path, String xml) =>
        archive.addFile(ArchiveFile.bytes(path, utf8.encode(xml)));

    add('[Content_Types].xml', _contentTypes(count));
    add('_rels/.rels', _rootRels);
    add('docProps/app.xml', _appXml);
    add('xl/workbook.xml', _workbook(tables, names));
    add('xl/_rels/workbook.xml.rels', _workbookRels(count));
    add('xl/styles.xml', _styles(locale));
    for (var i = 0; i < tables.length; i++) {
      add('xl/worksheets/sheet${i + 1}.xml', _sheet(tables[i]));
    }
    for (var i = 0; i < sheets.length; i++) {
      add(
        'xl/worksheets/sheet${tables.length + i + 1}.xml',
        _freeSheet(sheets[i]),
      );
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
    for (var i = 0; i < names.length; i++) {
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
    // La cabecera se repite en cada página impresa
    for (var i = 0; i < tables.length; i++) {
      final quoted = "'${names[i].replaceAll("'", "''")}'";
      b.write(
        '<definedName name="_xlnm.Print_Titles" localSheetId="$i">'
        '${_escape(quoted)}!\$1:\$1</definedName>',
      );
    }
    // Que la app que lo abra recalcule las fórmulas
    b.write('</definedNames><calcPr fullCalcOnLoad="1"/></workbook>');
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
        '<numFmts count="4">'
        '<numFmt numFmtId="164" formatCode="#,##0.00\\ &quot;€&quot;"/>'
        '<numFmt numFmtId="165" formatCode="$dateFormat"/>'
        '<numFmt numFmtId="166" formatCode="hh:mm"/>'
        '<numFmt numFmtId="167" formatCode="0.0%"/>'
        '</numFmts>'
        '<fonts count="4">'
        '<font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><name val="Calibri"/></font>'
        '<font><i/><sz val="10"/><color rgb="FF6B7280"/><name val="Calibri"/></font>'
        '<font><b/><sz val="15"/><color rgb="FF0F766E"/><name val="Calibri"/></font>'
        '</fonts>'
        '<fills count="4">'
        '<fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill>'
        '<fill><patternFill patternType="solid"><fgColor rgb="FFE6F2F0"/><bgColor indexed="64"/></patternFill></fill>'
        '<fill><patternFill patternType="solid"><fgColor rgb="FFFFF2B3"/><bgColor indexed="64"/></patternFill></fill>'
        '</fills>'
        '<borders count="3">'
        '<border><left/><right/><top/><bottom/><diagonal/></border>'
        '<border><left/><right/><top/><bottom style="thin"><color rgb="FF9CA3AF"/></bottom><diagonal/></border>'
        '<border><left/><right/><top style="thin"><color rgb="FF9CA3AF"/></top><bottom/><diagonal/></border>'
        '</borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="21">'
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
        '<xf numFmtId="167" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="167" fontId="1" fillId="0" borderId="2" xfId="0" applyFont="1" applyBorder="1" applyNumberFormat="1"/>'
        '<xf numFmtId="164" fontId="0" fillId="3" borderId="0" xfId="0" applyFill="1" applyNumberFormat="1"/>'
        '<xf numFmtId="167" fontId="0" fillId="3" borderId="0" xfId="0" applyFill="1" applyNumberFormat="1"/>'
        '<xf numFmtId="1" fontId="0" fillId="3" borderId="0" xfId="0" applyFill="1" applyNumberFormat="1"/>'
        '<xf numFmtId="0" fontId="3" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
        '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>'
        '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="right" vertical="center" wrapText="1"/></xf>'
        '<xf numFmtId="1" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1" applyAlignment="1"><alignment horizontal="left"/></xf>'
        '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center" indent="1"/></xf>'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment horizontal="left" indent="1"/></xf>'
        '</cellXfs>'
        '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
        '</styleSheet>';
  }

  static String _sheet(ExportTable table) {
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '$_fitToPage'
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
        'width="${_width(table, c)}" customWidth="1"/>',
      );
    }
    b.write('</cols><sheetData>');

    var row = 1;
    b.write('<row r="$row" ht="20" customHeight="1">');
    for (var c = 0; c < table.columns.length; c++) {
      // El título, del mismo lado que sus datos
      final column = table.columns[c];
      final style = _isAmount(column)
          ? _sHeaderRight
          : _afterAmount(table, c)
          ? _sHeaderIndent
          : _sHeader;
      b.write(_text(_ref(c, row), column.header, style));
    }
    b.write('</row>');

    for (final values in table.rows) {
      row++;
      b.write('<row r="$row">');
      for (var c = 0; c < table.columns.length; c++) {
        final value = c < values.length ? values[c] : null;
        b.write(
          value is String && _afterAmount(table, c)
              ? _text(_ref(c, row), value, _sIndent)
              : _cell(_ref(c, row), value, table.columns[c], false),
        );
      }
      b.write('</row>');
    }
    for (final totals in [?table.totals, ...table.footer]) {
      row++;
      b.write('<row r="$row">');
      for (var c = 0; c < table.columns.length; c++) {
        final value = c < totals.length ? totals[c] : null;
        b.write(_cell(_ref(c, row), value, table.columns[c], true));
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
    b.write(_page(landscape: true));
    b.write('</worksheet>');
    return b.toString();
  }

  static const _fitToPage = '<sheetPr><pageSetUpPr fitToPage="1"/></sheetPr>';

  /// A4 ajustado al ancho, con el nombre de la hoja y la página al pie.
  static String _page({required bool landscape}) =>
      '<pageMargins left="0.4" right="0.4" top="0.5" bottom="0.6" header="0.3" footer="0.3"/>'
      '<pageSetup paperSize="9" orientation="${landscape ? 'landscape' : 'portrait'}" fitToWidth="1" fitToHeight="0"/>'
      '<headerFooter><oddFooter>&amp;L&amp;A&amp;R&amp;P / &amp;N</oddFooter></headerFooter>';

  /// Columna de cantidades, que se alinea a la derecha.
  static bool _isAmount(ExportColumn column) =>
      !column.isId &&
      (column.type == ExportCellType.money ||
          column.type == ExportCellType.integer ||
          column.type == ExportCellType.percent);

  static bool _afterAmount(ExportTable table, int column) =>
      column > 0 &&
      table.columns[column].type == ExportCellType.text &&
      _isAmount(table.columns[column - 1]);

  /// Ancho de una columna: las de texto crecen hasta que quepa el más largo.
  static double _width(ExportTable table, int column) {
    const longest = 48.0;
    var width = table.columns[column].width;
    if (table.columns[column].type == ExportCellType.text) {
      for (final row in table.rows) {
        final value = column < row.length ? row[column] : null;
        if (value is! String || value.length <= width) continue;
        width = value.length < longest ? value.length.toDouble() : longest;
      }
    }
    return width + 2;
  }

  static String _freeSheet(ExportSheet sheet) {
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '$_fitToPage'
      '<sheetViews><sheetView workbookViewId="0" showGridLines="0"/></sheetViews>'
      '<sheetFormatPr defaultRowHeight="15"/><cols>',
    );
    for (var c = 0; c < sheet.widths.length; c++) {
      b.write(
        '<col min="${c + 1}" max="${c + 1}" '
        'width="${sheet.widths[c]}" customWidth="1"/>',
      );
    }
    b.write('</cols><sheetData>');
    for (var r = 0; r < sheet.rows.length; r++) {
      b.write('<row r="${r + 1}">');
      for (var c = 0; c < sheet.rows[r].length; c++) {
        final cell = sheet.rows[r][c];
        if (cell == null) continue;
        final ref = _ref(c, r + 1);
        final style = switch (cell.style) {
          SheetStyle.title => _sTitle,
          SheetStyle.section => _sSection,
          SheetStyle.label => _sLabel,
          SheetStyle.note => _sNote,
          SheetStyle.inputMoney => _sInputMoney,
          SheetStyle.inputPercent => _sInputPercent,
          SheetStyle.inputInteger => _sInputInteger,
          SheetStyle.money => _sMoney,
          SheetStyle.percent => _sPercent,
          SheetStyle.integer => _sInteger,
        };
        final value = cell.value;
        if (value is Formula) {
          b.write(_formula(ref, value, style));
        } else if (value is num) {
          b.write('<c r="$ref" s="$style"><v>$value</v></c>');
        } else {
          b.write(_text(ref, value.toString(), style));
        }
      }
      b.write('</row>');
    }
    b.write('</sheetData>${_page(landscape: false)}</worksheet>');
    return b.toString();
  }

  // ----------------------------------------------------------------- celdas

  static int _numberStyle(ExportCellType type, bool bold) => switch (type) {
    ExportCellType.money => bold ? _sBoldMoney : _sMoney,
    ExportCellType.integer => bold ? _sBoldInteger : _sInteger,
    ExportCellType.percent => bold ? _sBoldPercent : _sPercent,
    _ => bold ? _sBoldText : 0,
  };

  static String _formula(String ref, Formula f, int style) {
    final value = f.value;
    final text = value is String;
    return '<c r="$ref"${style == 0 ? '' : ' s="$style"'}${text ? ' t="str"' : ''}>'
        '<f>${_escape(f.expression)}</f>'
        '<v>${text ? _escape(value) : value}</v></c>';
  }

  static String _cell(
    String ref,
    Object? value,
    ExportColumn column,
    bool bold,
  ) {
    final type = column.type;
    if (value is Formula) {
      return _formula(ref, value, _numberStyle(type, bold));
    }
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
      // Redondeo a céntimos para no arrastrar 0.30000000000000004
      final number = type == ExportCellType.money && !column.exact
          ? (value * 100).round() / 100
          : value;
      final style = column.isId && !bold ? _sId : _numberStyle(type, bold);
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
  static List<String> _sheetNames(List<String> titles) {
    final used = <String>{};
    return [
      for (final title in titles)
        () {
          var base = title.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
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
