import '../../../l10n/generated/app_localizations.dart';
import '../../inventory/domain/product.dart';
import '../../packs/domain/pack.dart';
import 'export_table.dart';
import 'sales_export_tables.dart';

/// Inventario exportado (EXP-003): productos por categoría y nombre, con su
/// valor a coste y a precio de venta, su estado y una fila de totales. Los
/// desactivados solo entran con [includeInactive]. Los packs van en su hoja
/// (`PacksExportTable`); aquí, tras el total, solo lo que suman.
class InventoryExportTable {
  const InventoryExportTable._();

  static ExportTable build(
    List<Product> products,
    Map<int, String> categoryNames,
    AppLocalizations l, {
    bool includeInactive = true,
    List<Pack> packs = const [],
  }) {
    String? category(Product p) =>
        p.categoryId == null ? null : categoryNames[p.categoryId];

    final active = [
      for (final p in products)
        if (includeInactive || p.isActive) p,
    ];
    // Sin categoría al final; dentro, por nombre sin mayúsculas
    active.sort((a, b) {
      final ca = category(a)?.toLowerCase();
      final cb = category(b)?.toLowerCase();
      if (ca != cb) {
        if (ca == null) return 1;
        if (cb == null) return -1;
        return ca.compareTo(cb);
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    final rows = <List<Object?>>[];
    var units = 0;
    var costValue = 0.0;
    var saleValue = 0.0;
    for (var i = 0; i < active.length; i++) {
      final p = active[i];
      final r = i + 2;
      final cost = p.cost * p.units;
      final sale = p.price * p.units;
      units += p.units;
      costValue += cost;
      saleValue += sale;
      rows.add([
        productCode(p.id),
        p.name,
        category(p),
        // Un servicio no tiene stock: vacío, no «0» (parecería agotado)
        p.stockLimit,
        p.cost,
        p.price,
        p.isService ? null : Formula('D$r*E$r', cost),
        p.isService ? null : Formula('D$r*F$r', sale),
        p.isService ? null : Formula('H$r-G$r', sale - cost),
        // Al final, para no mover las letras que usa el simulador
        p.isActive ? l.exportStatusActive : l.exportStatusInactive,
        p.isService ? l.itemTypeService : l.itemTypeProduct,
      ]);
    }
    return ExportTable(
      title: l.exportSheetInventory,
      fileId: l.exportSheetInventory.toLowerCase(),
      columns: [
        ExportColumn(l.exportColCode, ExportCellType.text, width: 9),
        ExportColumn(l.exportColName, ExportCellType.text, width: 28),
        ExportColumn(l.exportColCategory, ExportCellType.text, width: 18),
        ExportColumn(l.exportColUnits, ExportCellType.integer, width: 9),
        ExportColumn(l.exportColCost, ExportCellType.money, width: 11),
        ExportColumn(l.exportColPrice, ExportCellType.money, width: 11),
        ExportColumn(l.exportColCostValue, ExportCellType.money, width: 14),
        ExportColumn(l.exportColSaleValue, ExportCellType.money, width: 14),
        ExportColumn(l.exportColPotential, ExportCellType.money, width: 15),
        ExportColumn(l.exportColStatus, ExportCellType.text, width: 13),
        ExportColumn(l.exportColType, ExportCellType.text, width: 10),
      ],
      rows: rows,
      totals: rows.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              null,
              SheetRefs.subtotal('D', rows.length, units),
              null,
              null,
              SheetRefs.subtotal('G', rows.length, costValue),
              SheetRefs.subtotal('H', rows.length, saleValue),
              SheetRefs.subtotal('I', rows.length, saleValue - costValue),
              null,
              null,
            ],
      footer: rows.isEmpty || packs.every((p) => p.units <= 0)
          ? const []
          : _withPacks(packs, l, rows.length, costValue, saleValue),
    );
  }

  /// «Packs montados» y «Total con packs»: las cifras del Inicio (DASH-001).
  /// Suma simple: filtrar la hoja no las cambia.
  static List<List<Object?>> _withPacks(
    List<Pack> packs,
    AppLocalizations l,
    int products,
    double costValue,
    double saleValue,
  ) {
    final units = packs.fold(0, (t, p) => t + p.units);
    final cost = packs.fold(0.0, (t, p) => t + p.unitCost * p.units);
    final sale = packs.fold(0.0, (t, p) => t + p.price * p.units);
    Formula ofPacks(String column, num value) => Formula(
      'SUM(${SheetRefs.range(l.exportSheetPacks, column, packs.length)})',
      value,
    );
    // Datos desde la fila 2, el total y, debajo, la de los packs
    final row = products + 3;
    Formula both(String column, num value) =>
        Formula('SUM(${column}2:$column${products + 1})+$column$row', value);
    return [
      [
        l.pdfPacksStockTitle,
        null,
        null,
        ofPacks('D', units),
        null,
        null,
        ofPacks('G', cost),
        ofPacks('H', sale),
        ofPacks('I', sale - cost),
        null,
      ],
      [
        l.exportTotalWithPacks,
        null,
        null,
        null,
        null,
        null,
        both('G', costValue + cost),
        both('H', saleValue + sale),
        both('I', saleValue + sale - costValue - cost),
        null,
      ],
    ];
  }
}
