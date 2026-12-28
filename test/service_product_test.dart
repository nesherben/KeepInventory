import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/dashboard/domain/dashboard_today_summary.dart';
import 'package:keepinventory/features/export/domain/inventory_export_table.dart';
import 'package:keepinventory/features/export/domain/sales_export_tables.dart';
import 'package:keepinventory/features/export/domain/ticket_pack.dart';
import 'package:keepinventory/features/history/domain/change_diff.dart';
import 'package:keepinventory/features/history/domain/change_entry.dart';
import 'package:keepinventory/features/inventory/domain/inventory_view.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/sales/domain/sale_cart.dart';
import 'package:keepinventory/features/sales/domain/sale_from_cart_factory.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// INV-016 y SALES-030 en la lógica pura
void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  final service = Product(
    id: 1,
    name: 'Grabado',
    units: 0,
    price: 5,
    cost: 1,
    isService: true,
  );
  final mug = Product(id: 2, name: 'Taza', units: 2, price: 8, cost: 3);
  final empty = Product(id: 3, name: 'Gorra', units: 0, price: 8, cost: 3);
  final all = [service, mug, empty];

  test('it is never low or out of stock', () {
    expect(service.stockLevel, StockLevel.ok);
    expect(service.stockLimit, isNull);
    final summary = InventorySummary.of(all);
    expect(
      (summary.products, summary.units, summary.lowStock, summary.outOfStock),
      (3, 2, 1, 1),
    );
    expect(summary.services, 1);
    expect(
      DashboardTodaySummary.from(const [], all, DateTime(2026, 12, 1)).restock,
      [empty, mug],
    );
  });

  test('it has its own filter and goes last when sorting by units', () {
    expect(InventoryView.apply(all, filter: InventoryFilter.services), [
      service,
    ]);
    expect(InventoryView.apply(all, filter: InventoryFilter.outOfStock), [
      empty,
    ]);
    for (final ascending in [true, false]) {
      expect(
        InventoryView.apply(
          all,
          sort: InventorySort.units,
          ascending: ascending,
        ).last,
        service,
      );
    }
  });

  test('the cart takes any quantity and keeps it when the catalog reloads', () {
    final cart = SaleCart();
    for (var i = 0; i < 50; i++) {
      final change = cart.addProduct(service);
      expect((change.applied, change.lastUnit), (true, false));
    }
    cart.loadCatalog(
      products: all,
      packs: const [],
      promotions: const {},
      combos: const [],
    );
    expect(cart.products[service], 50);
    expect(cart.addProduct(empty).applied, isFalse);
  });

  test('tickets and exports carry the mark', () {
    final sale = SaleFromCartFactory.create(
      date: DateTime(2026, 12, 1),
      products: {service: 2, mug: 1},
      packs: const {},
      promotions: const {},
    );
    expect(sale.items.map((i) => i.isService), [true, false]);
    expect(TicketModel.fromSale(sale).lines.map((i) => i.isService), [
      true,
      false,
    ]);
    final lines = SalesExportTables.lines([sale], l10n);
    expect(lines.rows.map((r) => r[2]), ['Servicio', 'Producto']);
  });

  test('exported stock is empty for a service, not zero', () {
    final table = InventoryExportTable.build([service, mug], const {}, l10n);
    final row = table.rows.firstWhere((r) => r[1] == 'Grabado');
    expect(row[3], isNull);
    expect(row.sublist(6, 9), [null, null, null]);
    expect(row.last, 'Servicio');
    expect(row.length, table.columns.length);
    expect(table.totals!.length, table.columns.length);
    expect(table.rows.last.last, 'Producto');
  });

  test('a type change is configuration', () {
    final diff = ChangeTracking.diff(
      ChangeEntity.product,
      before: {'name': 'a', 'is_service': null},
      after: {'name': 'a', 'is_service': 1},
    );
    expect(diff!.changedFields, ['is_service']);
  });
}
