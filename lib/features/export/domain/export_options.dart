import 'export_period.dart';
import 'label_sheet.dart';
import 'ticket_pack.dart';

/// Formato del archivo exportado (EXP-004, EXP-005).
enum ExportFormat {
  pdf('pdf'),
  xlsx('xlsx'),
  csv('csv');

  const ExportFormat(this.extension);
  final String extension;
}

/// Qué se exporta (EXP-001): tablas de datos o, en Google Play, el paquete
/// de tickets (EXP-012) o las pegatinas (EXP-013). Una sola cosa cada vez.
enum ExportMode { data, tickets, labels }

/// Lo que el usuario elige en la pantalla de exportar (EXP-001).
class ExportOptions {
  const ExportOptions({
    this.sales = true,
    this.inventory = true,
    this.period = const ExportPeriod.all(),
    this.includeHidden = true,
    this.includeInactive = true,
    this.format = ExportFormat.pdf,
    this.ticketList = false,
    this.mode = ExportMode.data,
    this.ticketPaper = TicketPaper.a4,
    this.labelCounts = const {},
    this.labelPaper = LabelPaper.a4x24,
    this.labelCode = LabelCode.barcode,
    this.labelName = true,
    this.labelPrice = true,
    this.labelStart = 1,
  });

  final bool sales;
  final bool inventory;
  final ExportPeriod period;

  /// Los tickets ocultos (SALES-023) entran salvo que se desmarque.
  final bool includeHidden;

  /// Los productos desactivados (borrado lógico) entran en el inventario y
  /// el simulador salvo que se desmarque (EXP-003).
  final bool includeInactive;
  final ExportFormat format;

  /// El PDF lleva además cada ticket con sus líneas (EXP-007).
  final bool ticketList;

  /// Datos o paquete de tickets (EXP-012).
  final ExportMode mode;
  final TicketPaper ticketPaper;

  /// Pegatinas por artículo (`p:12`, `k:3`) (EXP-013).
  final Map<String, int> labelCounts;
  final LabelPaper labelPaper;
  final LabelCode labelCode;
  final bool labelName;
  final bool labelPrice;

  /// Primera posición libre de la hoja A4 (1 = desde el principio).
  final int labelStart;

  bool get isTickets => mode == ExportMode.tickets;
  bool get isLabels => mode == ExportMode.labels;

  /// En Tickets siempre hay algo; en Pegatinas, alguna elegida; en Datos,
  /// Ventas o Inventario.
  bool get hasContent => switch (mode) {
    ExportMode.tickets => true,
    ExportMode.labels => labelCounts.values.any((c) => c > 0),
    ExportMode.data => sales || inventory,
  };

  /// Hay que leer las ventas del periodo (tablas o paquete de tickets).
  bool get needsSales => isTickets || (!isLabels && sales);

  ExportOptions copyWith({
    bool? sales,
    bool? inventory,
    ExportPeriod? period,
    bool? includeHidden,
    bool? includeInactive,
    ExportFormat? format,
    bool? ticketList,
    ExportMode? mode,
    TicketPaper? ticketPaper,
    Map<String, int>? labelCounts,
    LabelPaper? labelPaper,
    LabelCode? labelCode,
    bool? labelName,
    bool? labelPrice,
    int? labelStart,
  }) => ExportOptions(
    sales: sales ?? this.sales,
    inventory: inventory ?? this.inventory,
    period: period ?? this.period,
    includeHidden: includeHidden ?? this.includeHidden,
    includeInactive: includeInactive ?? this.includeInactive,
    format: format ?? this.format,
    ticketList: ticketList ?? this.ticketList,
    mode: mode ?? this.mode,
    ticketPaper: ticketPaper ?? this.ticketPaper,
    labelCounts: labelCounts ?? this.labelCounts,
    labelPaper: labelPaper ?? this.labelPaper,
    labelCode: labelCode ?? this.labelCode,
    labelName: labelName ?? this.labelName,
    labelPrice: labelPrice ?? this.labelPrice,
    labelStart: labelStart ?? this.labelStart,
  );
}
