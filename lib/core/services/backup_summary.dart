/// Qué lleva una copia (o los datos actuales), en cantidades.
class BackupSummary {
  const BackupSummary({
    required this.products,
    required this.sales,
    required this.schemaVersion,
    this.lastSale,
    this.appVersion,
  });

  /// Productos activos: los borrados son lógicos y no cuentan.
  final int products;

  /// Todas las ventas, también las de tickets ocultos.
  final int sales;
  final DateTime? lastSale;
  final int schemaVersion;
  final String? appVersion;

  /// ¿Lleva lo mismo? (lo descargado frente a lo que se confirmó).
  bool sameContent(BackupSummary other) =>
      products == other.products &&
      sales == other.sales &&
      lastSale == other.lastSale;
}

/// Compara los datos del móvil con los de una copia (BKP-005).
class BackupComparison {
  const BackupComparison({required this.current, required this.backup});

  /// null si el móvil no tiene datos o no se pueden leer: no se compara.
  final BackupSummary? current;
  final BackupSummary backup;

  int get missingProducts => _missing(current?.products, backup.products);
  int get missingSales => _missing(current?.sales, backup.sales);

  static int _missing(int? now, int copy) =>
      now == null || now <= copy ? 0 : now - copy;
}
