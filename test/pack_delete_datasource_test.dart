import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/app_version.dart';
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
    tempDir = await Directory.systemTemp.createTemp('pack_delete_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    db = await DatabaseHelper.instance.database;
  });

  setUp(() async {
    await db.delete('change_log');
    await db.delete('pack_items');
    await db.delete('packs');
    await db.delete('products');
  });

  tearDownAll(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  Future<int> productUnits(int id) async {
    final rows = await db.query('products', where: 'id = ?', whereArgs: [id]);
    return rows.first['units'] as int;
  }

  Future<Pack> createPack(int productId) async {
    await datasource.createPack(
      Pack(
        name: 'Lote',
        price: 10,
        units: 3,
        items: [PackItem(productId: productId, productName: 'A', quantity: 2)],
      ),
    );
    return (await datasource.getPacks()).single;
  }

  test('deleting a pack returns its components to stock', () async {
    final product = await db.insert('products', {
      'name': 'A',
      'units': 10,
      'price': 5.0,
      'cost': 1.0,
    });
    final pack = await createPack(product);
    expect(await productUnits(product), 4);

    await datasource.deletePack(pack);

    expect(await productUnits(product), 10);
    expect(await datasource.getPacks(), isEmpty);
  });

  test('deleting the same pack twice returns the stock only once', () async {
    final product = await db.insert('products', {
      'name': 'A',
      'units': 10,
      'price': 5.0,
      'cost': 1.0,
    });
    final pack = await createPack(product);

    // Doble toque en "Eliminar": dos borrados con el mismo objeto en memoria
    await Future.wait([
      datasource.deletePack(pack),
      datasource.deletePack(pack),
    ]);

    expect(await productUnits(product), 10);
  });

  test('uses the units stored in the database, not a stale copy', () async {
    final product = await db.insert('products', {
      'name': 'A',
      'units': 10,
      'price': 5.0,
      'cost': 1.0,
    });
    final pack = await createPack(product);
    // Se vendió 1 pack después de cargar la lista: quedan 2 en la BD
    await db.update(
      'packs',
      {'units': 2},
      where: 'id = ?',
      whereArgs: [pack.id],
    );

    await datasource.deletePack(pack);

    expect(await productUnits(product), 8);
  });
}
