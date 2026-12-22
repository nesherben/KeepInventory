/// Tipo de una columna exportada: decide el formato en cada archivo.
enum ExportCellType {
  /// Texto tal cual.
  text,

  /// Número entero (cantidades, unidades, nº de ticket).
  integer,

  /// Importe en euros: número en Excel/CSV, «1.234,50 €» en el PDF.
  money,

  /// Fecha (sin hora).
  date,

  /// Hora (`hh:mm`) de una fecha.
  time,

  /// Proporción (0,25 → «25 %»).
  percent,
}

/// Celda calculada (EXP-004): el Excel escribe la fórmula y su resultado;
/// CSV y PDF usan solo el resultado.
class Formula {
  const Formula(this.expression, this.value);

  /// Sin el «=» inicial y con nombres de función en inglés.
  final String expression;

  /// Resultado ya calculado (`num` o `String`).
  final Object value;

  /// El valor de una celda, sea fórmula o no.
  static Object? plain(Object? cell) => cell is Formula ? cell.value : cell;
}

class ExportColumn {
  const ExportColumn(
    this.header,
    this.type, {
    this.width = 14,
    this.exact = false,
    this.isId = false,
  });

  final String header;
  final ExportCellType type;

  /// Ancho aproximado en caracteres (columnas del Excel y proporciones del
  /// PDF).
  final double width;

  /// Importe sin redondear a céntimos en el Excel: lo usan las fórmulas
  /// (precio por unidad de un ticket ajustado).
  final bool exact;

  /// Número que identifica (nº de ticket), no una cantidad: va a la izquierda
  /// en el Excel, como un texto.
  final bool isId;
}

/// Una tabla de la exportación: el contrato común de los tres formatos.
/// Los valores son `String`, `int`, `double`, `DateTime`, [Formula] o null
/// (vacío).
class ExportTable {
  const ExportTable({
    required this.title,
    required this.fileId,
    required this.columns,
    required this.rows,
    this.totals,
    this.footer = const [],
    this.note,
  });

  /// Título (nombre de la hoja del Excel y sección del PDF).
  final String title;

  /// Parte del nombre del archivo CSV («ventas», «tickets»…).
  final String fileId;
  final List<ExportColumn> columns;
  final List<List<Object?>> rows;

  /// Fila de totales al final (en negrita), si tiene sentido. El CSV no la
  /// lleva: otro programa la sumaría como una fila más.
  final List<Object?>? totals;

  /// Filas de resumen tras los totales (solo en el Excel).
  final List<List<Object?>> footer;

  /// Aviso bajo la tabla (p. ej. tickets ocultos no incluidos).
  final String? note;
}

/// Referencias de Excel para las fórmulas entre hojas y columnas.
class SheetRefs {
  const SheetRefs._();

  /// `'Hoja'!$C$2:$C$n` con las [rows] filas de datos de la columna.
  static String range(String sheet, String column, int rows) =>
      "'${sheet.replaceAll("'", "''")}'!\$$column\$2:\$$column\$${rows + 1}";

  /// Total de una columna que respeta el filtro puesto en la hoja.
  static Formula subtotal(String column, int rows, num value) =>
      Formula('SUBTOTAL(9,${column}2:$column${rows + 1})', value);
}

/// Estilo de una celda de una hoja libre (no tabular).
enum SheetStyle {
  title,
  section,
  label,
  note,
  inputMoney,
  inputPercent,
  inputInteger,
  money,
  percent,
  integer,
}

class SheetCell {
  const SheetCell(this.value, this.style);

  /// `String`, `num` o [Formula].
  final Object value;
  final SheetStyle style;
}

/// Hoja del Excel que no es una tabla (el simulador, EXP-008).
class ExportSheet {
  const ExportSheet({
    required this.title,
    required this.widths,
    required this.rows,
  });

  final String title;
  final List<double> widths;

  /// Filas de celdas; null = celda vacía.
  final List<List<SheetCell?>> rows;
}
