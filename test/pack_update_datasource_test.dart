import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/app_version.dart';
import 'package:keepinventory/features/dashboard/data/datasources/dashboard_local_datasource.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/report_summary.dart';
import 'package:keepinventory/features/inventory/data/datasources/product_local_datasource.dart';
import 'package:keepinventory/features/packs/data/datasources/pack_local_datasource.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  AppVersion.currentForTesting = '0.0.0-test';

  late Directory tempDir;
  late Database db;
  final datasource = PackLocalDatasource();

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('pack_update_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    db = await DatabaseHelper.instance.database;
  });

  setUp(() async {
    for (final table in ['change_log', 'pack_items', 'packs', 'products']) {
      await db.delete(table);
    }
  });

  tearDownAll(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  Future<int> insertProduct(int units) => db.insert('products', {
    'name': 'Taza',
    'units': units,
    'price': 8.0,
    'cost': 3.0,
  });

  Future<int> unitsOf(int id) async =>
      (await db.query(
            'products',
            where: 'id = ?',
            whereArgs: [id],
          )).single['units']
          as int;

  Pack withUnits(Pack pack, int units) => Pack(
    id: pack.id,
    name: pack.name,
    price: pack.price,
    units: units,
    items: pack.items,
  );

  test('el almacén del PDF vale lo mismo que el del Inicio, con packs '
      '(EXP-007, DASH-001)', () async {
    final product = await insertProduct(20);
    await datasource.createPack(
      Pack(
        name: 'Regalo',
        price: 15,
        units: 2,
        items: [PackItem(productId: product, productName: 'Taza', quantity: 2)],
      ),
    );
    final stock = ReportSummary.from(
      options: const ExportOptions(sales: false),
      now: DateTime(2026, 12, 22),
      products: await ProductLocalDatasource().getProducts(),
      packs: await datasource.getPacks(),
    ).stock!;
    final home = DashboardLocalDatasource();
    expect(stock.packCost, 12);
    expect(stock.totalCost, await home.getInventoryCost());
    expect(stock.totalSale, await home.getExpectedRevenue());
  });

  test('two quick +1 taps with the same on-screen pack keep the stock '
      'balanced', () async {
    final product = await insertProduct(20);
    await datasource.createPack(
      Pack(
        name: 'Regalo',
        price: 15,
        units: 2,
        items: [PackItem(productId: product, productName: 'Taza', quantity: 2)],
      ),
    );
    final onScreen = (await datasource.getPacks()).single;
    expect(await unitsOf(product), 16);

    // El segundo toque llega antes de recargar la lista: mismo pack «viejo»
    await Future.wait([
      datasource.updatePack(onScreen, withUnits(onScreen, 3)),
      datasource.updatePack(onScreen, withUnits(onScreen, 3)),
    ]);

    final pack = (await datasource.getPacks()).single;
    // Sueltas + las encerradas en packs montados = las 20 de siempre
    expect(await unitsOf(product) + pack.units * 2, 20);
  });

  group('adjustPackUnits', () {
    Future<(int, int)> packOf(int stock, {int units = 1}) async {
      final product = await insertProduct(stock);
      await datasource.createPack(
        Pack(
          name: 'Regalo',
          price: 15,
          units: units,
          items: [
            PackItem(productId: product, productName: 'Taza', quantity: 2),
          ],
        ),
      );
      return ((await datasource.getPacks()).single.id!, product);
    }

    test('every quick tap counts and moves the components', () async {
      final (pack, product) = await packOf(10);
      await Future.wait([
        datasource.adjustPackUnits(pack, assemble: true),
        datasource.adjustPackUnits(pack, assemble: true),
        datasource.adjustPackUnits(pack, assemble: false),
      ]);
      expect((await datasource.getPacks()).single.units, 2);
      expect(await unitsOf(product), 6);
    });

    test('without components nothing changes', () async {
      final (pack, product) = await packOf(3);
      expect(await datasource.adjustPackUnits(pack, assemble: true), isFalse);
      expect((await datasource.getPacks()).single.units, 1);
      expect(await unitsOf(product), 1);
    });

    test('a pack with no units cannot be taken apart', () async {
      final (pack, product) = await packOf(4, units: 0);
      expect(await datasource.adjustPackUnits(pack, assemble: false), isFalse);
      expect(await unitsOf(product), 4);
    });
  });
}
