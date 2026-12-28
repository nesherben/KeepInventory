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

/// Las tres tablas de ventas: resumen, tickets y líneas (EXP-002). Los
/// importes, costes, beneficios y totales son fórmulas (EXP-004): el resumen
/// sale de los tickets y los tickets de sus líneas.
class SalesExportTables {
  const SalesExportTables._();

  /// [categories]: nombre de la categoría de cada producto, por su id.
  static List<ExportTable> build(
    SalesSelection selection,
    AppLocalizations l, {
    Map<int, String> categories = const {},
  }) {
    final note = selection.hiddenExcluded > 0
        ? l.exportHiddenExcluded(selection.hiddenExcluded)
        : null;
    final sold = lines(selection.sales, l, categories: categories);
    final listed = tickets(selection.sales, l, sold);
    return [summary(selection.sales, l, listed, note: note), listed, sold];
  }

  /// Coste de todo lo que lleva una venta.
  static double costOf(Sale s) =>
      s.items.fold<double>(0, (t, i) => t + (i.unitCost ?? 0) * i.quantity) +
      s.packItems.fold<double>(0, (t, p) => t + (p.unitCost ?? 0) * p.quantity);

  /// Feria o día al que pertenece cada venta, como en el historial.
  static Map<Sale, String> groupLabels(List<Sale> sales) => {
    for (final g in filterAndGroupSales(sales, '', showHidden: true))
      for (final s in g.allSales) s: g.label,
  };

  /// Una fila por feria o día (como el historial), con una columna por cada
  /// forma de pago que aparece.
  static ExportTable summary(
    List<Sale> sales,
    AppLocalizations l,
    ExportTable tickets, {
    String? note,
  }) {
    final groups = filterAndGroupSales(sales, '', showHidden: true);
    final allTotals = PaymentMethod.totalsOf(sales);
    final methods = [
      for (final m in PaymentMethod.values)
        if ((allTotals[m] ?? 0).abs() > 0.004) m,
    ];
    final n = tickets.rows.length;
    String col(String c) => SheetRefs.range(tickets.title, c, n);
    final labels = groupLabels(sales);

    // Excel compara textos sin distinguir mayúsculas: si dos grupos solo se
    // diferencian en eso, la fórmula los sumaría juntos y van como número
    bool unique(String label) =>
        groups
            .where((g) => g.label.toLowerCase() == label.toLowerCase())
            .length ==
        1;
    Object cell(SaleHistoryGroup g, String formula, num value) =>
        unique(g.label) ? Formula(formula, value) : value;

    final rows = <List<Object?>>[];
    for (var i = 0; i < groups.length; i++) {
      final g = groups[i];
      final r = i + 2;
      final inGroup = [
        for (final s in sales)
          if (labels[s] == g.label) s,
      ];
      final ofGroup = unique(g.label) ? inGroup : g.allSales;
      final totals = PaymentMethod.totalsOf(ofGroup);
      final total = ofGroup.fold<double>(0, (t, s) => t + s.totalAmount);
      final cost = ofGroup.fold<double>(0, (t, s) => t + costOf(s));
      final match = '(${col('K')}=A$r)';
      rows.add([
        g.label,
        DateTime.parse(g.datePrefix),
        cell(g, 'SUMPRODUCT(--$match)', ofGroup.length),
        cell(g, 'SUMPRODUCT($match*${col('F')})', total),
        cell(g, 'SUMPRODUCT($match*${col('G')})', cost),
        Formula('D$r-E$r', total - cost),
        Formula('IF(D$r=0,0,F$r/D$r)', total == 0 ? 0 : (total - cost) / total),
        for (final m in methods)
          cell(
            g,
            'SUMPRODUCT($match*(${col('E')}="'
            '${paymentMethodLabel(l, m).replaceAll('"', '""')}")*${col('F')})',
            totals[m] ?? 0.0,
          ),
      ]);
    }

    final total = sales.fold<double>(0, (t, s) => t + s.totalAmount);
    final cost = sales.fold<double>(0, (t, s) => t + costOf(s));
    final last = rows.length + 1;
    return ExportTable(
      title: l.exportSheetSummary,
      fileId: _fileId(l.exportSheetSummary),
      note: note,
      columns: [
        ExportColumn(l.exportColGroup, ExportCellType.text, width: 26),
        ExportColumn(l.exportColDate, ExportCellType.date, width: 12),
        ExportColumn(l.exportColTickets, ExportCellType.integer, width: 9),
        ExportColumn(l.exportColTotal, ExportCellType.money, width: 13),
        ExportColumn(l.exportColCost, ExportCellType.money, width: 12),
        ExportColumn(l.exportColProfit, ExportCellType.money, width: 12),
        ExportColumn(l.exportColMargin, ExportCellType.percent, width: 9),
        for (final m in methods)
          ExportColumn(paymentMethodLabel(l, m), ExportCellType.money),
      ],
      rows: rows,
      totals: sales.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              SheetRefs.subtotal('C', rows.length, sales.length),
              SheetRefs.subtotal('D', rows.length, total),
              SheetRefs.subtotal('E', rows.length, cost),
              SheetRefs.subtotal('F', rows.length, total - cost),
              Formula(
                'IF(D${last + 1}=0,0,F${last + 1}/D${last + 1})',
                total == 0 ? 0 : (total - cost) / total,
              ),
              for (var i = 0; i < methods.length; i++)
                SheetRefs.subtotal(
                  String.fromCharCode('H'.codeUnitAt(0) + i),
                  rows.length,
                  allTotals[methods[i]] ?? 0.0,
                ),
            ],
    );
  }

  /// Un ticket por fila. Total y coste salen de sus líneas.
  static ExportTable tickets(
    List<Sale> sales,
    AppLocalizations l,
    ExportTable lines,
  ) {
    final n = lines.rows.length;
    String col(String c) => SheetRefs.range(lines.title, c, n);
    final amounts = <Object?, double>{};
    for (final row in lines.rows) {
      amounts[row[0]] =
          (amounts[row[0]] ?? 0) + (Formula.plain(row[9]) as double);
    }
    final labels = groupLabels(sales);
    final rows = <List<Object?>>[];
    for (var i = 0; i < sales.length; i++) {
      final s = sales[i];
      final r = i + 2;
      final cost = costOf(s);
      // La fórmula solo si las líneas cuadran con lo cobrado
      final adds =
          n > 0 && ((amounts[s.id] ?? 0) - s.totalAmount).abs() < 0.005;
      rows.add([
        s.id,
        s.date,
        s.date,
        s.fairName,
        paymentMethodLabel(l, s.paymentMethod),
        adds
            ? Formula('SUMIF(${col('A')},A$r,${col('J')})', s.totalAmount)
            : s.totalAmount,
        n > 0 ? Formula('SUMIF(${col('A')},A$r,${col('L')})', cost) : cost,
        Formula('F$r-G$r', s.totalAmount - cost),
        s.refundedAmount > 0.004 ? s.refundedAmount : null,
        s.hidden ? l.exportYes : null,
        labels[s],
      ]);
    }
    final total = sales.fold<double>(0, (t, s) => t + s.totalAmount);
    final cost = sales.fold<double>(0, (t, s) => t + costOf(s));
    final refunded = sales.fold<double>(0, (t, s) => t + s.refundedAmount);
    return ExportTable(
      title: l.exportSheetTickets,
      fileId: _fileId(l.exportSheetTickets),
      columns: [
        ExportColumn(
          l.exportColTicket,
          ExportCellType.integer,
          width: 10,
          isId: true,
        ),
        ExportColumn(l.exportColDate, ExportCellType.date, width: 12),
        ExportColumn(l.exportColTime, ExportCellType.time, width: 8),
        ExportColumn(l.exportColFair, ExportCellType.text, width: 22),
        ExportColumn(l.exportColPayment, ExportCellType.text, width: 16),
        ExportColumn(l.exportColTotal, ExportCellType.money, width: 12),
        ExportColumn(l.exportColCost, ExportCellType.money, width: 12),
        ExportColumn(l.exportColProfit, ExportCellType.money, width: 12),
        ExportColumn(l.exportColRefunded, ExportCellType.money, width: 12),
        ExportColumn(l.exportColHidden, ExportCellType.text, width: 9),
        ExportColumn(l.exportColGroup, ExportCellType.text, width: 22),
      ],
      rows: rows,
      totals: sales.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              null,
              null,
              null,
              SheetRefs.subtotal('F', rows.length, total),
              SheetRefs.subtotal('G', rows.length, cost),
              SheetRefs.subtotal('H', rows.length, total - cost),
              // Sin devoluciones, vacío (no «0,00 €»)
              refunded.abs() > 0.004
                  ? SheetRefs.subtotal('I', rows.length, refunded)
                  : null,
              null,
              null,
            ],
    );
  }

  /// Un producto, pack o producto de combo por fila. El importe es el del
  /// ticket: `precio × cantidad`, con el precio ya ajustado (SALES-012).
  /// Al final, su feria o día, forma de pago y categoría, para filtrar sin
  /// cruzar tablas (los packs no tienen categoría).
  static ExportTable lines(
    List<Sale> sales,
    AppLocalizations l, {
    Map<int, String> categories = const {},
  }) {
    final labels = groupLabels(sales);
    final rows = <List<Object?>>[];
    var quantities = 0;
    var amounts = 0.0;
    var costs = 0.0;

    void add({
      required Sale sale,
      required String type,
      required String code,
      required String name,
      required String? combo,
      required int quantity,
      required double price,
      required double original,
      required double unitCost,
      String? category,
    }) {
      final r = rows.length + 2;
      final amount = price * quantity;
      final cost = unitCost * quantity;
      quantities += quantity;
      amounts += amount;
      costs += cost;
      rows.add([
        sale.id,
        sale.date,
        type,
        code,
        name,
        combo,
        quantity,
        price,
        original,
        Formula('G$r*H$r', amount),
        unitCost,
        Formula('G$r*K$r', cost),
        Formula('J$r-L$r', amount - cost),
        // Al final, para no mover las letras de las fórmulas
        labels[sale],
        paymentMethodLabel(l, sale.paymentMethod),
        category,
      ]);
    }

    for (final s in sales) {
      final comboNames = {for (final c in s.combos) c.id: c.name};
      for (final item in s.items) {
        add(
          sale: s,
          type: item.isService ? l.itemTypeService : l.exportTypeProduct,
          code: productCode(item.productId),
          name: item.productName ?? '',
          combo: comboNames[item.saleComboId],
          quantity: item.quantity,
          price: item.historicalPrice * s.adjustmentFactor,
          original: item.originalPrice,
          unitCost: item.unitCost ?? 0,
          category: categories[item.productId],
        );
      }
      for (final pack in s.packItems) {
        add(
          sale: s,
          type: l.exportTypePack,
          code: packCode(pack.packId),
          name: pack.packName ?? '',
          combo: null,
          quantity: pack.quantity,
          price: pack.historicalPrice * s.adjustmentFactor,
          original: pack.historicalPrice,
          unitCost: pack.unitCost ?? 0,
        );
      }
    }
    return ExportTable(
      title: l.exportSheetLines,
      fileId: _fileId(l.exportSheetLines),
      columns: [
        ExportColumn(
          l.exportColTicket,
          ExportCellType.integer,
          width: 10,
          isId: true,
        ),
        ExportColumn(l.exportColDate, ExportCellType.date, width: 12),
        ExportColumn(l.exportColType, ExportCellType.text, width: 10),
        ExportColumn(l.exportColCode, ExportCellType.text, width: 9),
        ExportColumn(l.exportColName, ExportCellType.text, width: 28),
        ExportColumn(l.exportColCombo, ExportCellType.text, width: 18),
        ExportColumn(l.exportColQuantity, ExportCellType.integer, width: 9),
        ExportColumn(
          l.exportColUnitPrice,
          ExportCellType.money,
          width: 13,
          exact: true,
        ),
        ExportColumn(l.exportColOriginalPrice, ExportCellType.money, width: 14),
        ExportColumn(l.exportColAmount, ExportCellType.money, width: 12),
        ExportColumn(l.exportColUnitCost, ExportCellType.money, width: 13),
        ExportColumn(l.exportColCost, ExportCellType.money, width: 12),
        ExportColumn(l.exportColProfit, ExportCellType.money, width: 12),
        ExportColumn(l.exportColGroup, ExportCellType.text, width: 22),
        ExportColumn(l.exportColPayment, ExportCellType.text, width: 16),
        ExportColumn(l.exportColCategory, ExportCellType.text, width: 18),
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
              null,
              SheetRefs.subtotal('G', rows.length, quantities),
              null,
              null,
              SheetRefs.subtotal('J', rows.length, amounts),
              null,
              SheetRefs.subtotal('L', rows.length, costs),
              SheetRefs.subtotal('M', rows.length, amounts - costs),
              null,
              null,
              null,
            ],
    );
  }
}

/// Códigos para cruzar las tablas entre sí y con el inventario (EXP-005).
String productCode(int? id) => 'P-${id ?? 0}';
String packCode(int? id) => 'PK-${id ?? 0}';

/// Identificador en minúsculas para el nombre del archivo CSV.
String _fileId(String title) => title.toLowerCase();
