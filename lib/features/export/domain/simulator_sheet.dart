import '../../../l10n/generated/app_localizations.dart';
import '../../inventory/domain/product.dart';
import '../../packs/domain/pack.dart';
import 'export_table.dart';

/// Supuestos de partida del simulador: el usuario los cambia en el Excel.
class SimulatorAssumptions {
  const SimulatorAssumptions({
    this.priceChange = 0,
    this.discount = 0,
    this.sellThrough = 0.5,
    this.expenses = 0,
    this.days = 1,
    this.cardShare = 0,
    this.cardFee = 0.015,
  });

  final double priceChange;
  final double discount;
  final double sellThrough;
  final double expenses;
  final int days;
  final double cardShare;
  final double cardFee;
}

/// Pestaña «Simulador» del Excel (EXP-008): celdas editables y resultados
/// con fórmulas sobre la hoja de inventario. Los resultados guardados son los
/// de los supuestos de partida.
class SimulatorSheet {
  const SimulatorSheet._();

  static ExportSheet build(
    List<Product> products,
    ExportTable inventory,
    AppLocalizations l, {
    SimulatorAssumptions a = const SimulatorAssumptions(),
    bool includeInactive = true,
    List<Pack> packs = const [],
  }) {
    // Mismo filtro que la hoja de inventario (EXP-003)
    final active = [
      for (final p in products)
        if (includeInactive || p.isActive) p,
    ];
    // Un pack montado es una unidad más que se puede vender
    final units =
        active.fold<int>(0, (t, p) => t + p.units) +
        packs.fold<int>(0, (t, p) => t + p.units);
    final saleValue =
        active.fold<double>(0, (t, p) => t + p.price * p.units) +
        packs.fold<double>(0, (t, p) => t + p.price * p.units);
    final costValue =
        active.fold<double>(0, (t, p) => t + p.cost * p.units) +
        packs.fold<double>(0, (t, p) => t + p.unitCost * p.units);

    // Suma simple (no SUBTOTAL): filtrar el inventario no cambia el simulador
    Object stock(String column, num value) => inventory.rows.isEmpty
        ? value
        : Formula(
            'SUM(${SheetRefs.range(inventory.title, column, inventory.rows.length)})'
            '${packs.isEmpty ? '' : '+SUM(${SheetRefs.range(l.exportSheetPacks, column, packs.length)})'}',
            value,
          );

    final sold = (units * a.sellThrough).round();
    final price =
        (units == 0 ? 0.0 : saleValue / units) *
        (1 + a.priceChange) *
        (1 - a.discount);
    final cost = units == 0 ? 0.0 : costValue / units;
    final income = sold * price;
    final cogs = sold * cost;
    final fees = income * a.cardShare * a.cardFee;
    final profit = income - cogs - fees - a.expenses;
    final unitMargin = price * (1 - a.cardShare * a.cardFee) - cost;
    final Object breakEven = units == 0 || a.expenses <= 0
        ? 0
        : (unitMargin <= 0
              ? l.simNotCovered
              : (a.expenses / unitMargin).ceil());

    const margin = 'B20*(1-B10*B11)-B21';
    List<SheetCell?> row(String label, Object value, SheetStyle style) => [
      SheetCell(label, SheetStyle.label),
      SheetCell(value, style),
    ];
    List<SheetCell?> section(String title) => [
      SheetCell(title, SheetStyle.section),
      const SheetCell('', SheetStyle.section),
    ];

    return ExportSheet(
      title: l.exportSheetSimulator,
      widths: const [34, 16],
      // Las fórmulas usan el número de fila: no mover filas sin ajustarlas
      rows: [
        [SheetCell(l.simTitle, SheetStyle.title)], // 1
        [SheetCell(l.simHint, SheetStyle.note)],
        const [],
        section(l.simInputs), // 4
        row(l.simPriceChange, a.priceChange, SheetStyle.inputPercent), // 5
        row(l.simDiscount, a.discount, SheetStyle.inputPercent),
        row(l.simSellThrough, a.sellThrough, SheetStyle.inputPercent), // 7
        row(l.simExpenses, a.expenses, SheetStyle.inputMoney),
        row(l.simDays, a.days, SheetStyle.inputInteger), // 9
        row(l.simCardShare, a.cardShare, SheetStyle.inputPercent),
        row(l.simCardFee, a.cardFee, SheetStyle.inputPercent), // 11
        const [],
        section(l.simStock), // 13
        row(l.simUnits, stock('D', units), SheetStyle.integer), // 14
        row(l.exportColSaleValue, stock('H', saleValue), SheetStyle.money),
        row(l.exportColCostValue, stock('G', costValue), SheetStyle.money),
        const [],
        section(l.simResults), // 18
        row(
          l.simSoldUnits,
          Formula('ROUND(B14*B7,0)', sold),
          SheetStyle.integer,
        ),
        row(
          l.simAvgPrice,
          Formula('IF(B14=0,0,B15/B14)*(1+B5)*(1-B6)', price),
          SheetStyle.money,
        ), // 20
        row(
          l.simAvgCost,
          Formula('IF(B14=0,0,B16/B14)', cost),
          SheetStyle.money,
        ),
        row(l.simIncome, Formula('B19*B20', income), SheetStyle.money), // 22
        row(l.simCogs, Formula('B19*B21', cogs), SheetStyle.money),
        row(l.simFees, Formula('B22*B10*B11', fees), SheetStyle.money),
        row(l.simExpenses, Formula('B8', a.expenses), SheetStyle.money), // 25
        row(l.simProfit, Formula('B22-B23-B24-B25', profit), SheetStyle.money),
        row(
          l.simPerDay,
          Formula('IF(B9<=0,0,B26/B9)', a.days <= 0 ? 0 : profit / a.days),
          SheetStyle.money,
        ),
        row(
          l.simBreakEven,
          Formula(
            'IF(B14=0,0,IF(B8<=0,0,IF($margin<=0,'
            '"${l.simNotCovered.replaceAll('"', '""')}",'
            'ROUNDUP(B8/($margin),0))))',
            breakEven,
          ),
          SheetStyle.integer,
        ),
      ],
    );
  }
}
