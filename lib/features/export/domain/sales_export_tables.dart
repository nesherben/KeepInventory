import '../../../l10n/generated/app_localizations.dart';
import '../../sales/domain/sale.dart';
import '../../sales/presentation/sale_history_group.dart';
import 'export_options.dart';
import 'export_table.dart';

/// Nombre visible de un método de pago, sin `BuildContext`.
String paymentMethodLabel(AppLocalizations l, PaymentMethod m) => switch (m) {
  PaymentMethod.cash => l.paymentCash,
  PaymentMethod.card => l.paymentCard,
  PaymentMethod.paypal => l.paymentPaypal,
  PaymentMethod.bizum => l.paymentBizum,
  PaymentMethod.unspecified => l.paymentUnspecified,
};

/// Ventas ya filtradas por periodo y ocultos, y cuántos ocultos se quedaron
/// fuera (para avisarlo).
class SalesSelection {
  const SalesSelection(this.sales, this.hiddenExcluded);

  final List<Sale> sales;
  final int hiddenExcluded;

  /// Aplica el periodo y la opción de ocultos (EXP-002). Mantiene el orden
  /// recibido (el historial: de más reciente a más antigua).
  factory SalesSelection.from(
    List<Sale> all,
    ExportOptions options,
    DateTime now,
  ) {
    final inPeriod = [
      for (final s in all)
        if (options.period.contains(s, now)) s,
    ];
    if (options.includeHidden) return SalesSelection(inPeriod, 0);
    final shown = [
      for (final s in inPeriod)
        if (!s.hidden) s,
    ];
    return SalesSelection(shown, inPeriod.length - shown.length);
  }

  double get total => sales.fold(0.0, (t, s) => t + s.totalAmount);
}

/// Las tres tablas de ventas: resumen, tickets y líneas (EXP-002).
class SalesExportTables {
  const SalesExportTables._();

  static List<ExportTable> build(SalesSelection selection, AppLocalizations l) {
    final note = selection.hiddenExcluded > 0
        ? l.exportHiddenExcluded(selection.hiddenExcluded)
        : null;
    return [
      summary(selection.sales, l, note: note),
      tickets(selection.sales, l),
      lines(selection.sales, l),
    ];
  }

  /// Una fila por feria o día (como el historial), con una columna por cada
  /// forma de pago que aparece.
  static ExportTable summary(
    List<Sale> sales,
    AppLocalizations l, {
    String? note,
  }) {
    final groups = filterAndGroupSales(sales, '', showHidden: true);
    final allTotals = PaymentMethod.totalsOf(sales);
    final methods = [
      for (final m in PaymentMethod.values)
        if ((allTotals[m] ?? 0).abs() > 0.004) m,
    ];
    return ExportTable(
      title: l.exportSheetSummary,
      fileId: _fileId(l.exportSheetSummary),
      note: note,
      columns: [
        ExportColumn(l.exportColGroup, ExportCellType.text, width: 26),
        ExportColumn(l.exportColDate, ExportCellType.date, width: 12),
        ExportColumn(l.exportColTickets, ExportCellType.integer, width: 9),
        ExportColumn(l.exportColTotal, ExportCellType.money, width: 13),
        for (final m in methods)
          ExportColumn(paymentMethodLabel(l, m), ExportCellType.money),
      ],
      rows: [
        for (final g in groups)
          () {
            final totals = PaymentMethod.totalsOf(g.allSales);
            return <Object?>[
              g.label,
              DateTime.parse(g.datePrefix),
              g.allSales.length,
              g.total,
              for (final m in methods) totals[m],
            ];
          }(),
      ],
      totals: sales.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              sales.length,
              sales.fold<double>(0, (t, s) => t + s.totalAmount),
              for (final m in methods) allTotals[m],
            ],
    );
  }

  /// Un ticket por fila.
  static ExportTable tickets(List<Sale> sales, AppLocalizations l) {
    return ExportTable(
      title: l.exportSheetTickets,
      fileId: _fileId(l.exportSheetTickets),
      columns: [
        ExportColumn(l.exportColTicket, ExportCellType.integer, width: 10),
        ExportColumn(l.exportColDate, ExportCellType.date, width: 12),
        ExportColumn(l.exportColTime, ExportCellType.time, width: 8),
        ExportColumn(l.exportColFair, ExportCellType.text, width: 22),
        ExportColumn(l.exportColPayment, ExportCellType.text, width: 16),
        ExportColumn(l.exportColTotal, ExportCellType.money, width: 12),
        ExportColumn(l.exportColRefunded, ExportCellType.money, width: 12),
        ExportColumn(l.exportColHidden, ExportCellType.text, width: 9),
      ],
      rows: [
        for (final s in sales)
          [
            s.id,
            s.date,
            s.date,
            s.fairName,
            paymentMethodLabel(l, s.paymentMethod),
            s.totalAmount,
            s.refundedAmount > 0.004 ? s.refundedAmount : null,
            s.hidden ? l.exportYes : null,
          ],
      ],
      totals: sales.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              null,
              null,
              null,
              sales.fold<double>(0, (t, s) => t + s.totalAmount),
              // Sin devoluciones, vacío (no «0,00 €»)
              _orNull(sales.fold<double>(0, (t, s) => t + s.refundedAmount)),
              null,
            ],
    );
  }

  /// Un producto, pack o producto de combo por fila. El importe es el del
  /// ticket: `precio × cantidad × ajuste` (SALES-012).
  static ExportTable lines(List<Sale> sales, AppLocalizations l) {
    final rows = <List<Object?>>[];
    for (final s in sales) {
      final comboNames = {for (final c in s.combos) c.id: c.name};
      for (final item in s.items) {
        rows.add([
          s.id,
          s.date,
          l.exportTypeProduct,
          item.productName ?? '',
          comboNames[item.saleComboId],
          item.quantity,
          item.historicalPrice * s.adjustmentFactor,
          item.originalPrice,
          item.historicalPrice * item.quantity * s.adjustmentFactor,
        ]);
      }
      for (final pack in s.packItems) {
        rows.add([
          s.id,
          s.date,
          l.exportTypePack,
          pack.packName ?? '',
          null,
          pack.quantity,
          pack.historicalPrice * s.adjustmentFactor,
          pack.historicalPrice,
          pack.historicalPrice * pack.quantity * s.adjustmentFactor,
        ]);
      }
    }
    return ExportTable(
      title: l.exportSheetLines,
      fileId: _fileId(l.exportSheetLines),
      columns: [
        ExportColumn(l.exportColTicket, ExportCellType.integer, width: 10),
        ExportColumn(l.exportColDate, ExportCellType.date, width: 12),
        ExportColumn(l.exportColType, ExportCellType.text, width: 10),
        ExportColumn(l.exportColName, ExportCellType.text, width: 28),
        ExportColumn(l.exportColCombo, ExportCellType.text, width: 18),
        ExportColumn(l.exportColQuantity, ExportCellType.integer, width: 9),
        ExportColumn(l.exportColUnitPrice, ExportCellType.money, width: 13),
        ExportColumn(l.exportColOriginalPrice, ExportCellType.money, width: 14),
        ExportColumn(l.exportColAmount, ExportCellType.money, width: 12),
      ],
      rows: rows,
      totals: rows.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              null,
              null,
              null,
              rows.fold<int>(0, (t, r) => t + (r[5] as int)),
              null,
              null,
              rows.fold<double>(0, (t, r) => t + (r[8] as double)),
            ],
    );
  }
}

double? _orNull(double v) => v.abs() > 0.004 ? v : null;

/// Identificador en minúsculas para el nombre del archivo CSV.
String _fileId(String title) => title.toLowerCase();
