import 'export_period.dart';

/// Formato del archivo exportado (EXP-004, EXP-005).
enum ExportFormat {
  xlsx('xlsx'),
  pdf('pdf'),
  csv('csv');

  const ExportFormat(this.extension);
  final String extension;
}

/// Lo que el usuario elige en la pantalla de exportar (EXP-001).
class ExportOptions {
  const ExportOptions({
    this.sales = true,
    this.inventory = true,
    this.period = const ExportPeriod.all(),
    this.includeHidden = false,
    this.format = ExportFormat.xlsx,
    this.ticketList = false,
  });

  final bool sales;
  final bool inventory;
  final ExportPeriod period;

  /// Los tickets ocultos (SALES-023) quedan fuera salvo que se pida.
  final bool includeHidden;
  final ExportFormat format;

  /// El PDF lleva además cada ticket con sus líneas (EXP-007).
  final bool ticketList;

  bool get hasContent => sales || inventory;

  ExportOptions copyWith({
    bool? sales,
    bool? inventory,
    ExportPeriod? period,
    bool? includeHidden,
    ExportFormat? format,
    bool? ticketList,
  }) => ExportOptions(
    sales: sales ?? this.sales,
    inventory: inventory ?? this.inventory,
    period: period ?? this.period,
    includeHidden: includeHidden ?? this.includeHidden,
    format: format ?? this.format,
    ticketList: ticketList ?? this.ticketList,
  );
}
