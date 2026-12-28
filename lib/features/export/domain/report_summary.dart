import 'dart:math' as math;

import '../../inventory/domain/inventory_view.dart';
import '../../inventory/domain/product.dart';
import '../../packs/domain/pack.dart';
import '../../sales/domain/sale.dart';
import '../../sales/presentation/sale_history_group.dart';
import 'export_options.dart';
import 'export_period.dart';
import 'sales_export_tables.dart';

/// Con qué se compara el periodo del informe.
enum ReportComparisonKind { previousMonth, previousYear, otherFairs }

class ReportComparison {
  const ReportComparison(
    this.kind, {
    required this.income,
    required this.profit,
  });

  final ReportComparisonKind kind;

  /// Caja y beneficio de referencia (con ferias, la media de las demás).
  final double income;
  final double profit;
}

/// Una barra de una gráfica o una fila con su valor.
class ReportPoint {
  const ReportPoint(this.label, this.value);
  final String label;
  final double value;
}

/// Qué agrupa la primera gráfica.
enum ReportSeriesKind { groups, months }

/// Las cifras de una feria o día.
class ReportGroup {
  const ReportGroup({
    required this.label,
    required this.date,
    required this.tickets,
    required this.income,
    required this.cost,
    required this.mainPayment,
  });

  final String label;
  final DateTime date;
  final int tickets;
  final double income;
  final double cost;
  final PaymentMethod mainPayment;

  double get profit => income - cost;
  double get margin => income == 0 ? 0 : profit / income;
}

/// Ventas del informe (EXP-007).
class ReportSales {
  const ReportSales({
    required this.tickets,
    required this.income,
    required this.cost,
    required this.productsWithoutCost,
    required this.comparison,
    required this.seriesKind,
    required this.series,
    required this.topProducts,
    required this.otherProfit,
    required this.payments,
    required this.groups,
  });

  final int tickets;
  final double income;
  final double cost;

  /// Productos o packs vendidos con coste 0: su beneficio es su venta.
  final int productsWithoutCost;
  final ReportComparison? comparison;

  /// Vacía si no dice nada (un solo punto).
  final ReportSeriesKind seriesKind;
  final List<ReportPoint> series;

  /// Beneficio de los [ReportSummary.maxProducts] mejores; vacía si solo se
  /// vendió uno.
  final List<ReportPoint> topProducts;

  /// Beneficio del resto de productos (null si caben todos).
  final double? otherProfit;

  /// Cobrado por forma de pago, de mayor a menor; vacía si solo hay una.
  final List<(PaymentMethod, double)> payments;

  /// Ferias y días, de más antiguo a más reciente.
  final List<ReportGroup> groups;

  double get profit => income - cost;
  double get margin => income == 0 ? 0 : profit / income;
  double get avgTicket => tickets == 0 ? 0 : income / tickets;
}

/// Estado del almacén.
class ReportStock {
  const ReportStock({
    required this.products,
    required this.units,
    required this.costValue,
    required this.saleValue,
    required this.outOfStock,
    required this.lowStock,
    this.packs = const [],
  });

  /// Primero agotados y con poco stock; luego, por valor de venta.
  final List<Product> products;

  /// Unidades y valor de los productos sueltos, sin los packs.
  final int units;
  final double costValue;
  final double saleValue;
  final int outOfStock;
  final int lowStock;

  /// Packs con unidades montadas, por valor de venta. Lo que llevan dentro ya
  /// no está en las unidades de [products].
  final List<Pack> packs;

  int get packUnits => packs.fold(0, (t, p) => t + p.units);
  double get packCost => packs.fold(0.0, (t, p) => t + p.unitCost * p.units);
  double get packSale => packs.fold(0.0, (t, p) => t + p.price * p.units);

  /// Productos y packs juntos: las mismas cifras que el Inicio (DASH-001).
  double get totalCost => costValue + packCost;
  double get totalSale => saleValue + packSale;
  double get potentialProfit => totalSale - totalCost;
}

/// Todo lo que pinta el PDF, calculado aparte para poder probarlo.
class ReportSummary {
  const ReportSummary({this.sales, this.stock});

  static const maxProducts = 10;
  static const maxBars = 12;

  final ReportSales? sales;
  final ReportStock? stock;

  /// [all] son todas las ventas (para comparar con periodos anteriores) y
  /// [products] el inventario, con sus [packs]; null = esa parte no se exporta.
  factory ReportSummary.from({
    required ExportOptions options,
    required DateTime now,
    List<Sale>? all,
    List<Product>? products,
    List<Pack> packs = const [],
  }) => ReportSummary(
    sales: all == null ? null : _sales(all, options, now),
    stock: products == null ? null : _stock(products, packs),
  );

  static double _income(Iterable<Sale> sales) =>
      sales.fold(0.0, (t, s) => t + s.totalAmount);

  static double _cost(Iterable<Sale> sales) =>
      sales.fold(0.0, (t, s) => t + SalesExportTables.costOf(s));

  static ReportSales _sales(
    List<Sale> all,
    ExportOptions options,
    DateTime now,
  ) {
    final sales = SalesSelection.from(all, options, now).sales;
    final income = _income(sales);

    final profits = <String, double>{};
    final free = <String>{};
    for (final s in sales) {
      void add(String key, String name, int quantity, double price, double? c) {
        final label = '$key\u0000$name';
        profits[label] =
            (profits[label] ?? 0) +
            quantity * (price * s.adjustmentFactor - (c ?? 0));
        if ((c ?? 0) <= 0) free.add(key);
      }

      for (final i in s.items) {
        add(
          productCode(i.productId),
          i.productName ?? '',
          i.quantity,
          i.historicalPrice,
          i.unitCost,
        );
      }
      for (final p in s.packItems) {
        add(
          packCode(p.packId),
          p.packName ?? '',
          p.quantity,
          p.historicalPrice,
          p.unitCost,
        );
      }
    }
    final ranked = profits.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = ranked.length < 2
        ? const <ReportPoint>[]
        : [
            for (final e in ranked.take(maxProducts))
              ReportPoint(e.key.split('\u0000')[1], e.value),
          ];
    final other = ranked.length <= maxProducts
        ? null
        : ranked.skip(maxProducts).fold<double>(0, (t, e) => t + e.value);

    final totals = PaymentMethod.totalsOf(sales);
    final payments = [
      for (final e in totals.entries)
        if (e.value.abs() > 0.004) (e.key, e.value),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    final groups = [
      for (final g in filterAndGroupSales(sales, '', showHidden: true))
        () {
          final byMethod = PaymentMethod.totalsOf(g.allSales);
          return ReportGroup(
            label: g.label,
            // La primera venta: ordena las ferias de varios días
            date: g.allSales
                .map((s) => s.date)
                .reduce((a, b) => a.isBefore(b) ? a : b),
            tickets: g.allSales.length,
            income: g.total,
            cost: _cost(g.allSales),
            mainPayment: byMethod.entries
                .reduce((a, b) => b.value > a.value ? b : a)
                .key,
          );
        }(),
    ]..sort((a, b) => a.date.compareTo(b.date));

    final (kind, series) = _series(sales, groups);
    return ReportSales(
      tickets: sales.length,
      income: income,
      cost: _cost(sales),
      productsWithoutCost: free.length,
      comparison: sales.length < 2 ? null : _compare(all, options, now),
      seriesKind: kind,
      series: series,
      topProducts: top,
      otherProfit: other,
      payments: payments.length < 2 ? const [] : payments,
      groups: groups,
    );
  }

  /// Beneficio por feria o día; con muchos, por mes.
  static (ReportSeriesKind, List<ReportPoint>) _series(
    List<Sale> sales,
    List<ReportGroup> groups,
  ) {
    final months = <DateTime, double>{};
    for (final s in sales) {
      final month = DateTime(s.date.year, s.date.month);
      months[month] =
          (months[month] ?? 0) + s.totalAmount - SalesExportTables.costOf(s);
    }
    if (groups.length > maxBars && months.length > 1) {
      final keys = months.keys.toList()..sort();
      return (
        ReportSeriesKind.months,
        [
          for (final m in keys.skip(math.max(0, keys.length - maxBars)))
            ReportPoint(
              '${m.month.toString().padLeft(2, '0')}/${m.year}',
              months[m]!,
            ),
        ],
      );
    }
    final last = groups.skip(math.max(0, groups.length - maxBars)).toList();
    return (
      ReportSeriesKind.groups,
      last.length < 2
          ? const []
          : [for (final g in last) ReportPoint(g.label, g.profit)],
    );
  }

  static ReportComparison? _compare(
    List<Sale> all,
    ExportOptions options,
    DateTime now,
  ) {
    final visible = [
      for (final s in all)
        if (options.includeHidden || !s.hidden) s,
    ];
    final period = options.period;

    ReportComparison? between(
      ReportComparisonKind kind,
      DateTime from,
      DateTime to,
    ) {
      final previous = [
        for (final s in visible)
          if (!s.date.isBefore(from) && s.date.isBefore(to)) s,
      ];
      if (previous.isEmpty) return null;
      final income = _income(previous);
      return ReportComparison(
        kind,
        income: income,
        profit: income - _cost(previous),
      );
    }

    switch (period.kind) {
      case ExportPeriodKind.thisMonth || ExportPeriodKind.lastMonth:
        final from = period.bounds(now)!.$1;
        return between(
          ReportComparisonKind.previousMonth,
          DateTime(from.year, from.month - 1),
          from,
        );
      case ExportPeriodKind.thisYear:
        return between(
          ReportComparisonKind.previousYear,
          DateTime(now.year - 1),
          DateTime(now.year),
        );
      case ExportPeriodKind.fair:
        final current = period.fairName!.trim().toLowerCase();
        final others = <String, List<Sale>>{};
        for (final s in visible) {
          final name = s.fairName?.trim().toLowerCase();
          if (name == null || name.isEmpty || name == current) continue;
          others.putIfAbsent(name, () => []).add(s);
        }
        if (others.isEmpty) return null;
        final sales = others.values.expand((s) => s);
        final income = _income(sales);
        return ReportComparison(
          ReportComparisonKind.otherFairs,
          income: income / others.length,
          profit: (income - _cost(sales)) / others.length,
        );
      case ExportPeriodKind.all ||
          ExportPeriodKind.thisWeek ||
          ExportPeriodKind.range ||
          ExportPeriodKind.day:
        return null;
    }
  }

  static ReportStock _stock(List<Product> products, List<Pack> packs) {
    final active = [
      for (final p in products)
        if (p.isActive) p,
    ];
    // Los servicios, sin stock que vigilar, van al final
    int rank(Product p) => p.isService
        ? 2
        : p.stockLevel == StockLevel.ok
        ? 1
        : 0;
    active.sort((a, b) {
      final byLevel = rank(a).compareTo(rank(b));
      if (byLevel != 0) return byLevel;
      if (rank(a) == 0) return a.units.compareTo(b.units);
      return (b.price * b.units).compareTo(a.price * a.units);
    });
    int count(StockLevel level) =>
        active.where((p) => p.stockLevel == level).length;
    return ReportStock(
      products: active,
      units: active.fold(0, (t, p) => t + math.max(0, p.units)),
      costValue: active.fold(0.0, (t, p) => t + p.cost * p.units),
      saleValue: active.fold(0.0, (t, p) => t + p.price * p.units),
      outOfStock: count(StockLevel.out),
      lowStock: count(StockLevel.low),
      packs: [
        for (final p in packs)
          if (p.units > 0) p,
      ]..sort((a, b) => (b.price * b.units).compareTo(a.price * a.units)),
    );
  }
}
