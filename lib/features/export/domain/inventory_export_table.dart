import '../../../l10n/generated/app_localizations.dart';
import '../../inventory/domain/product.dart';
import 'export_table.dart';
import 'sales_export_tables.dart';

/// Inventario exportado (EXP-003): productos por categoría y nombre, con su
/// valor a coste y a precio de venta, su estado y una fila de totales. Los
/// desactivados solo entran con [includeInactive].
class InventoryExportTable {
  const InventoryExportTable._();

  static ExportTable build(
    List<Product> products,
    Map<int, String> categoryNames,
    AppLocalizations l, {
    bool includeInactive = true,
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
        p.units,
        p.cost,
        p.price,
        Formula('D$r*E$r', cost),
        Formula('D$r*F$r', sale),
        Formula('H$r-G$r', sale - cost),
        // Al final, para no mover las letras que usa el simulador
        p.isActive ? l.exportStatusActive : l.exportStatusInactive,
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
            ],
    );
  }
}
