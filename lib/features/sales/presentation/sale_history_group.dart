import '../domain/sale.dart';

/// Tickets de una misma feria o de un mismo día, con sus totales.
class SaleHistoryGroup {
  const SaleHistoryGroup({
    required this.key,
    required this.datePrefix,
    required this.sales,
    List<Sale>? allSales,
  }) : allSales = allSales ?? sales;

  final String key;
  final String datePrefix;

  /// Tickets que se pintan (sin los ocultos, salvo con «Mostrar ocultos»).
  final List<Sale> sales;

  /// Todos los tickets del grupo, ocultos incluidos: son los que cuentan
  /// en el total y en el desglose (SALES-023).
  final List<Sale> allSales;

  /// Clave interna: `fair:nombre` o `day:dd/mm/aaaa`.
  bool get isFair => key.startsWith('fair:');

  String get fairName => isFair ? key.substring('fair:'.length) : '';

  /// Lo que se muestra: nombre de la feria o la fecha.
  String get label => key.substring(key.indexOf(':') + 1);

  double get total => allSales.fold(0, (sum, sale) => sum + sale.totalAmount);

  /// Ocultos que cuentan en el total pero no se pintan.
  int get hiddenCount => allSales.length - sales.length;
}

List<SaleHistoryGroup> filterAndGroupSales(
  List<Sale> sales,
  String searchQuery, {
  bool showHidden = false,
}) {
  final query = searchQuery.toLowerCase();
  final filteredSales = sales.where((sale) {
    final matchesFair =
        sale.fairName != null && sale.fairName!.toLowerCase().contains(query);
    final matchesTicketId = sale.id.toString().contains(query);
    final matchesItem = sale.items.any(
      (item) => (item.productName ?? '').toLowerCase().contains(query),
    );
    final matchesPack = sale.packItems.any(
      (pack) => (pack.packName ?? '').toLowerCase().contains(query),
    );

    return matchesFair || matchesTicketId || matchesItem || matchesPack;
  });

  final groupedSales = <String, List<Sale>>{};
  final groupDatePrefixes = <String, String>{};
  for (final sale in filteredSales) {
    final day = sale.date.day.toString().padLeft(2, '0');
    final month = sale.date.month.toString().padLeft(2, '0');
    final year = sale.date.year.toString();
    final dateKey = '$day/$month/$year';
    final datePrefix = '$year-$month-$day';
    final groupKey = sale.fairName != null && sale.fairName!.isNotEmpty
        ? 'fair:${sale.fairName}'
        : 'day:$dateKey';

    groupedSales.putIfAbsent(groupKey, () => []).add(sale);
    groupDatePrefixes[groupKey] = datePrefix;
  }

  return [
    for (final entry in groupedSales.entries)
      if (_visible(entry.value, showHidden) case final shown
          when shown.isNotEmpty)
        SaleHistoryGroup(
          key: entry.key,
          datePrefix: groupDatePrefixes[entry.key]!,
          sales: shown,
          allSales: entry.value,
        ),
  ];
}

List<Sale> _visible(List<Sale> sales, bool showHidden) => showHidden
    ? sales
    : [
        for (final s in sales)
          if (!s.hidden) s,
      ];
