import '../../../l10n/generated/app_localizations.dart';
import '../../inventory/domain/product.dart';
import 'export_table.dart';

/// Inventario exportado (EXP-003): productos activos por categoría y nombre,
/// con su valor a coste y a precio de venta, y una fila de totales.
class InventoryExportTable {
  const InventoryExportTable._();

  static ExportTable build(
    List<Product> products,
    Map<int, String> categoryNames,
    AppLocalizations l,
  ) {
    String? category(Product p) =>
        p.categoryId == null ? null : categoryNames[p.categoryId];

    final active = [
      for (final p in products)
        if (p.isActive) p,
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

    final rows = [
      for (final p in active)
        <Object?>[
          p.name,
          category(p),
          p.units,
          p.cost,
          p.price,
          p.cost * p.units,
          p.price * p.units,
        ],
    ];
    return ExportTable(
      title: l.exportSheetInventory,
      fileId: l.exportSheetInventory.toLowerCase(),
      columns: [
        ExportColumn(l.exportColName, ExportCellType.text, width: 28),
        ExportColumn(l.exportColCategory, ExportCellType.text, width: 18),
        ExportColumn(l.exportColUnits, ExportCellType.integer, width: 9),
        ExportColumn(l.exportColCost, ExportCellType.money, width: 11),
        ExportColumn(l.exportColPrice, ExportCellType.money, width: 11),
        ExportColumn(l.exportColCostValue, ExportCellType.money, width: 14),
        ExportColumn(l.exportColSaleValue, ExportCellType.money, width: 14),
      ],
      rows: rows,
      totals: rows.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              active.fold<int>(0, (t, p) => t + p.units),
              null,
              null,
              active.fold<double>(0, (t, p) => t + p.cost * p.units),
              active.fold<double>(0, (t, p) => t + p.price * p.units),
            ],
    );
  }
}
