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
}

class ExportColumn {
  const ExportColumn(this.header, this.type, {this.width = 14});

  final String header;
  final ExportCellType type;

  /// Ancho aproximado en caracteres (columnas del Excel y proporciones del
  /// PDF).
  final double width;
}

/// Una tabla de la exportación: el contrato común de los tres formatos.
/// Los valores son `String`, `int`, `double`, `DateTime` o null (vacío).
class ExportTable {
  const ExportTable({
    required this.title,
    required this.fileId,
    required this.columns,
    required this.rows,
    this.totals,
    this.note,
  });

  /// Título (nombre de la hoja del Excel y sección del PDF).
  final String title;

  /// Parte del nombre del archivo CSV («ventas», «tickets»…).
  final String fileId;
  final List<ExportColumn> columns;
  final List<List<Object?>> rows;

  /// Fila de totales al final (en negrita), si tiene sentido.
  final List<Object?>? totals;

  /// Aviso bajo la tabla (p. ej. tickets ocultos no incluidos).
  final String? note;
}
