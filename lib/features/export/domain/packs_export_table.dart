import '../../../l10n/generated/app_localizations.dart';
import '../../packs/domain/pack.dart';
import 'export_table.dart';
import 'sales_export_tables.dart';

/// Packs exportados (EXP-003), aparte de los productos: lo que llevan, sus
/// unidades montadas y su valor. El coste es el de los productos de dentro.
/// Unidades y valores usan las mismas letras que la hoja de inventario.
class PacksExportTable {
  const PacksExportTable._();

  static ExportTable build(List<Pack> packs, AppLocalizations l) {
    final sorted = [...packs]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final rows = <List<Object?>>[
      for (final (i, p) in sorted.indexed)
        [
          packCode(p.id),
          p.name,
          p.items
              .map((item) => '${item.quantity}× ${item.productName ?? '?'}')
              .join(', '),
          p.units,
          p.unitCost,
          p.price,
          Formula('D${i + 2}*E${i + 2}', p.unitCost * p.units),
          Formula('D${i + 2}*F${i + 2}', p.price * p.units),
          Formula('H${i + 2}-G${i + 2}', (p.price - p.unitCost) * p.units),
        ],
    ];
    double sum(int column) => rows.fold(
      0.0,
      (t, row) => t + (Formula.plain(row[column])! as num).toDouble(),
    );
    return ExportTable(
      title: l.exportSheetPacks,
      fileId: l.exportSheetPacks.toLowerCase(),
      columns: [
        ExportColumn(l.exportColCode, ExportCellType.text, width: 9),
        ExportColumn(l.exportColName, ExportCellType.text, width: 28),
        ExportColumn(l.exportColContents, ExportCellType.text, width: 30),
        ExportColumn(l.exportColUnits, ExportCellType.integer, width: 9),
        ExportColumn(l.exportColCost, ExportCellType.money, width: 11),
        ExportColumn(l.exportColPrice, ExportCellType.money, width: 11),
        ExportColumn(l.exportColCostValue, ExportCellType.money, width: 14),
        ExportColumn(l.exportColSaleValue, ExportCellType.money, width: 14),
        ExportColumn(l.exportColPotential, ExportCellType.money, width: 15),
      ],
      rows: rows,
      totals: rows.isEmpty
          ? null
          : [
              l.exportTotalRow,
              null,
              null,
              SheetRefs.subtotal('D', rows.length, sum(3).round()),
              null,
              null,
              SheetRefs.subtotal('G', rows.length, sum(6)),
              SheetRefs.subtotal('H', rows.length, sum(7)),
              SheetRefs.subtotal('I', rows.length, sum(8)),
            ],
    );
  }
}
