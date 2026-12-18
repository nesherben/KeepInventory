import '../../sales/domain/sale.dart';
import 'export_options.dart';
import 'sales_export_tables.dart';

/// Cifras del resumen que va junto a «Exportar» (EXP-001): cuántos tickets
/// entran con las opciones elegidas, su importe y los ocultos que se dejan
/// fuera. Puro, para recalcularlo al momento al cambiar cualquier opción.
class ExportSummary {
  const ExportSummary({required this.sales, required this.hiddenExcluded});

  /// [all]: todas las ventas, como las da el historial.
  factory ExportSummary.from(
    List<Sale> all,
    ExportOptions options,
    DateTime now,
  ) {
    if (!options.needsSales) {
      return const ExportSummary(sales: [], hiddenExcluded: 0);
    }
    final selection = SalesSelection.from(all, options, now);
    return ExportSummary(
      sales: selection.sales,
      hiddenExcluded: selection.hiddenExcluded,
    );
  }

  /// Los tickets que saldrán, en el orden recibido.
  final List<Sale> sales;
  final int hiddenExcluded;

  int get tickets => sales.length;
  double get total => sales.fold(0.0, (t, s) => t + s.totalAmount);
  bool get isEmpty => sales.isEmpty;

  /// Nº de tickets de cada feria, para la hoja de periodo. [includeHidden]
  /// como en la exportación: sin él, los ocultos no cuentan.
  static Map<String, int> ticketsByFair(
    List<Sale> all, {
    required bool includeHidden,
  }) {
    final counts = <String, int>{};
    for (final s in all) {
      final fair = s.fairName;
      if (fair == null || (s.hidden && !includeHidden)) continue;
      counts[fair] = (counts[fair] ?? 0) + 1;
    }
    return counts;
  }
}
