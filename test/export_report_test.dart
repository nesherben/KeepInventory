import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/domain/export_table.dart';
import 'package:keepinventory/features/export/domain/inventory_export_table.dart';
import 'package:keepinventory/features/export/domain/report_summary.dart';
import 'package:keepinventory/features/export/domain/simulator_sheet.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

Sale _sale(
  int id,
  DateTime date, {
  String? fair,
  int product = 1,
  String name = 'Taza',
  double price = 10,
  double cost = 4,
  PaymentMethod method = PaymentMethod.cash,
}) => Sale(
  id: id,
  date: date,
  totalAmount: price,
  fairName: fair,
  paymentMethod: method,
  items: [
    SaleItem(
      productId: product,
      productName: name,
      quantity: 1,
      historicalPrice: price,
      unitCost: cost,
    ),
  ],
);

void main() {
  final now = DateTime(2026, 12, 16);

  ReportSales report(List<Sale> all, [ExportPeriod? period]) =>
      ReportSummary.from(
        options: ExportOptions(period: period ?? const ExportPeriod.all()),
        now: now,
        all: all,
      ).sales!;

  group('ReportSummary', () {
    test('profit, margin and average ticket', () {
      final r = report([
        _sale(1, DateTime(2026, 12, 1)),
        _sale(2, DateTime(2026, 12, 2), price: 30, method: PaymentMethod.card),
      ]);
      expect(r.income, 40);
      expect(r.profit, 32);
      expect(r.margin, closeTo(0.8, 1e-9));
      expect(r.avgTicket, 20);
      expect(r.payments.first, (PaymentMethod.card, 30.0));
      expect(r.series.map((p) => p.value), [6, 26]);
      expect(r.groups, hasLength(2));
    });

    test('groups go by their first sale', () {
      final r = report([
        _sale(1, DateTime(2026, 3, 9), fair: 'A'),
        _sale(2, DateTime(2026, 3, 1), fair: 'B'),
        _sale(3, DateTime(2026, 2, 1), fair: 'A'),
      ]);
      expect(r.groups.map((g) => g.label), ['A', 'B']);
    });

    test('a single ticket has no charts nor comparison', () {
      final r = report([
        _sale(1, DateTime(2026, 11, 1)),
        _sale(2, DateTime(2026, 12, 2)),
      ], const ExportPeriod.thisMonth());
      expect(r.tickets, 1);
      expect(r.series, isEmpty);
      expect(r.topProducts, isEmpty);
      expect(r.payments, isEmpty);
      expect(r.comparison, isNull);
    });

    test('month is compared with the previous one', () {
      final r = report([
        _sale(1, DateTime(2026, 11, 20), price: 14),
        _sale(2, DateTime(2026, 12, 2)),
        _sale(3, DateTime(2026, 12, 3)),
      ], const ExportPeriod.thisMonth());
      expect(r.comparison!.kind, ReportComparisonKind.previousMonth);
      expect(r.comparison!.income, 14);
      expect(r.comparison!.profit, 10);
    });

    test('fair is compared with the average of the others', () {
      final r = report([
        _sale(1, DateTime(2026, 1, 1), fair: 'A'),
        _sale(2, DateTime(2026, 1, 2), fair: 'A'),
        _sale(3, DateTime(2026, 2, 1), fair: 'B', price: 20),
        _sale(4, DateTime(2026, 3, 1), fair: 'C', price: 40),
      ], const ExportPeriod.fair('A'));
      expect(r.comparison!.kind, ReportComparisonKind.otherFairs);
      expect(r.comparison!.income, 30);
      expect(r.comparison!.profit, 26);
    });

    test('more than 10 products are grouped and free ones counted', () {
      final r = report([
        for (var i = 1; i <= 12; i++)
          _sale(
            i,
            DateTime(2026, 12, i),
            product: i,
            name: 'P$i',
            price: i.toDouble(),
            cost: 0,
          ),
      ]);
      expect(r.topProducts, hasLength(10));
      expect(r.topProducts.first.label, 'P12');
      expect(r.otherProfit, 3);
      expect(r.productsWithoutCost, 12);
    });

    test('many days are charted by month', () {
      final r = report([
        for (var i = 0; i < 20; i++) _sale(i, DateTime(2026, 1 + i % 3, 1 + i)),
      ]);
      expect(r.seriesKind, ReportSeriesKind.months);
      expect(r.series.map((p) => p.label), ['01/2026', '02/2026', '03/2026']);
    });

    test('stock only: out and low first, then by value', () {
      final s = ReportSummary.from(
        options: const ExportOptions(sales: false),
        now: now,
        products: [
          Product(name: 'Mucho', units: 10, price: 2, cost: 1),
          Product(name: 'Caro', units: 5, price: 20, cost: 5),
          Product(name: 'Poco', units: 2, price: 1, cost: 1),
          Product(name: 'Cero', units: 0, price: 1, cost: 1),
        ],
      );
      expect(s.sales, isNull);
      expect(s.stock!.products.map((p) => p.name), [
        'Cero',
        'Poco',
        'Caro',
        'Mucho',
      ]);
      expect(s.stock!.outOfStock, 1);
      expect(s.stock!.lowStock, 1);
      expect(s.stock!.saleValue, 122);
      expect(s.stock!.potentialProfit, 85);
    });
  });

  test('EXP-007: los packs montados suman al total, pero van aparte', () {
    Pack pack(String name, int units) => Pack(
      name: name,
      price: 15,
      units: units,
      items: [
        PackItem(productId: 1, productName: 'Taza', quantity: 2, unitCost: 4),
        PackItem(productId: 2, productName: 'Pin', quantity: 1, unitCost: 1),
      ],
    );
    final s = ReportSummary.from(
      options: const ExportOptions(sales: false),
      now: now,
      products: [Product(name: 'Taza', units: 10, price: 8, cost: 4)],
      packs: [pack('Regalo', 3), pack('Sin montar', 0)],
    ).stock!;
    expect(s.packs.map((p) => p.name), ['Regalo']);
    expect((s.units, s.packUnits), (10, 3));
    expect((s.costValue, s.packCost, s.totalCost), (40, 27, 67));
    expect((s.saleValue, s.packSale, s.totalSale), (80, 45, 125));
    expect(s.potentialProfit, 58);
  });

  group('SimulatorSheet', () {
    late AppLocalizations l;
    setUpAll(() async {
      l = await AppLocalizations.delegate.load(const Locale('es'));
    });

    ExportSheet build(List<Product> products, SimulatorAssumptions a) =>
        SimulatorSheet.build(
          products,
          InventoryExportTable.build(products, const {}, l),
          l,
          a: a,
        );

    // Las fórmulas apuntan a filas fijas (B19 = unidades vendidas…)
    Object value(ExportSheet s, int row) =>
        Formula.plain(s.rows[row - 1][1]!.value)!;

    final products = [Product(name: 'Taza', units: 10, price: 10, cost: 4)];

    test('results from the stock and the assumptions', () {
      final s = build(products, const SimulatorAssumptions(expenses: 12));
      expect(value(s, 14), 10);
      expect(value(s, 19), 5);
      expect(value(s, 22), 50.0);
      expect(value(s, 26), 50 - 20 - 12);
      expect(value(s, 28), 2);
      expect(
        (s.rows[13][1]!.value as Formula).expression,
        r"SUM('Inventario'!$D$2:$D$2)",
      );
    });

    test('raising expenses lowers profit and raises break-even units', () {
      final a = build(products, const SimulatorAssumptions(expenses: 12));
      final b = build(products, const SimulatorAssumptions(expenses: 36));
      expect(value(b, 26) as double, lessThan(value(a, 26) as double));
      expect(value(b, 28) as int, greaterThan(value(a, 28) as int));
    });

    test('empty stock gives zeros without dividing', () {
      final s = build(const [], const SimulatorAssumptions(expenses: 10));
      expect(value(s, 19), 0);
      expect(value(s, 20), 0.0);
      expect(value(s, 28), 0);
    });

    test('a loss per unit never covers the expenses', () {
      final s = build([
        Product(name: 'Ruina', units: 3, price: 1, cost: 2),
      ], const SimulatorAssumptions(expenses: 5));
      expect(value(s, 28), l.simNotCovered);
    });
  });
}
