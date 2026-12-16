import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/database/database_migration_runner.dart';
import 'package:keepinventory/core/services/app_version.dart';
import 'package:keepinventory/features/dashboard/data/datasources/dashboard_local_datasource.dart';
import 'package:keepinventory/features/sales/data/datasources/sale_local_datasource.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// SALES-024: el coste se congela en la venta.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  AppVersion.currentForTesting = '0.0.0-test';

  late Directory tempDir;
  late Database db;
  final sales = SaleLocalDatasource();
  final dashboard = DashboardLocalDatasource();

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('sale_cost_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    db = await DatabaseHelper.instance.database;
  });

  setUp(() async {
    for (final table in [
      'sale_refunds',
      'sale_items',
      'sale_packs',
      'sales',
      'pack_items',
      'packs',
      'products',
    ]) {
      await db.delete(table);
    }
  });

  tearDownAll(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  Future<int> product(double cost) => db.insert('products', {
    'name': 'Taza',
    'units': 10,
    'price': 10.0,
    'cost': cost,
  });

  Sale saleOf(int productId, {int quantity = 2, int? packId}) => Sale(
    date: DateTime(2026, 11, 1),
    totalAmount: 10.0 * quantity,
    items: [
      SaleItem(
        productId: productId,
        productName: 'Taza',
        quantity: quantity,
        historicalPrice: 10,
        originalPrice: 10,
      ),
    ],
    packItems: [
      if (packId != null)
        SalePackItem(
          saleId: 0,
          packId: packId,
          packName: 'Pack',
          quantity: 1,
          historicalPrice: 15,
        ),
    ],
  );

  test('un cambio de coste no altera las ventas ya hechas', () async {
    final id = await product(4);
    final packId = await db.insert('packs', {
      'name': 'Pack',
      'price': 15.0,
      'units': 3,
    });
    await db.insert('pack_items', {
      'pack_id': packId,
      'product_id': id,
      'quantity': 2,
    });
    await sales.processSale(saleOf(id, packId: packId));
    await db.update('products', {'cost': 6.0});

    final items = await db.query('sale_items');
    expect(items.single['unit_cost'], 4.0);
    final packs = await db.query('sale_packs');
    expect(packs.single['unit_cost'], 8.0);
    // 2 × (10 − 4) + 1 × (15 − 8)
    expect(await dashboard.getActualNetProfit(), 19);
    expect((await dashboard.getDailyNetProfits()).values.single, 19);
  });

  test('una devolución parcial conserva el coste de la línea', () async {
    final id = await product(4);
    await sales.processSale(saleOf(id));
    await db.update('products', {'cost': 6.0});
    final sale = (await sales.getSales()).single;

    await sales.processPartialRefund(
      originalSale: sale,
      itemsToRefund: {sale.items.single: 1},
      packsToRefund: {},
      restockAsComponents: false,
      customRefundAmount: 10,
    );

    expect((await db.query('sale_items')).single['unit_cost'], 4.0);
  });

  test('las ventas de antes se rellenan con el coste actual', () async {
    final id = await product(3);
    final saleId = await db.insert('sales', {
      'date': DateTime(2026).toIso8601String(),
      'total_amount': 10.0,
    });
    await db.insert('sale_items', {
      'sale_id': saleId,
      'product_id': id,
      'quantity': 1,
      'historical_price': 10.0,
    });

    for (final sql in DatabaseMigrationRunner.saleCostBackfill) {
      await db.execute(sql);
    }

    expect((await db.query('sale_items')).single['unit_cost'], 3.0);
  });
}
