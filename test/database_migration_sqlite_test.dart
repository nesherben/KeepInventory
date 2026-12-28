import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_migration_runner.dart';
import 'package:keepinventory/core/database/database_schema_creator.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('v23 upgrade preserves existing inventory and sales data', () async {
    final directory = await Directory.systemTemp.createTemp(
      'ki_migration_v23_test',
    );
    final path = p.join(directory.path, 'inventory.db');
    Database? db;

    try {
      db = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 23,
          onCreate: (database, version) =>
              DatabaseSchemaCreator.create(execute: database.execute),
        ),
      );
      await db.execute('ALTER TABLE products DROP COLUMN is_service');
      await db.execute('ALTER TABLE sale_items DROP COLUMN is_service');
      await db.execute('ALTER TABLE pack_items DROP COLUMN unstocked');
      await db.execute('DROP INDEX idx_products_barcode');
      await db.execute('DROP INDEX idx_packs_barcode');
      await db.execute('ALTER TABLE products DROP COLUMN barcode');
      await db.execute('ALTER TABLE packs DROP COLUMN barcode');

      await db.insert('products', {
        'id': 41,
        'name': 'Gorra',
        'units': 7,
        'price': 12.5,
        'cost': 4.25,
      });
      await db.insert('packs', {
        'id': 8,
        'name': 'Pack feria',
        'price': 20.0,
        'units': 2,
      });
      await db.insert('pack_items', {
        'pack_id': 8,
        'product_id': 41,
        'quantity': 2,
      });
      await db.insert('sales', {
        'id': 17,
        'date': '2025-05-01',
        'total_amount': 25.0,
      });
      await db.insert('sale_items', {
        'id': 23,
        'sale_id': 17,
        'product_id': 41,
        'quantity': 2,
        'historical_price': 12.5,
        'unit_cost': 4.25,
      });
      await db.close();
      db = null;

      db = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 25,
          onUpgrade: (database, oldVersion, newVersion) =>
              DatabaseMigrationRunner.upgrade(
                oldVersion: oldVersion,
                execute: database.execute,
                query: database.rawQuery,
              ),
        ),
      );

      expect(await db.getVersion(), 25);
      expect(await db.query('pack_items', columns: ['quantity', 'unstocked']), [
        {'quantity': 2, 'unstocked': 0},
      ]);
      // Lo que ya había son productos (INV-016)
      for (final table in ['products', 'sale_items']) {
        expect(await db.query(table, columns: ['is_service']), [
          {'is_service': 0},
        ]);
      }
      expect(
        await db.query(
          'products',
          columns: ['id', 'name', 'units', 'price', 'cost', 'barcode'],
        ),
        [
          {
            'id': 41,
            'name': 'Gorra',
            'units': 7,
            'price': 12.5,
            'cost': 4.25,
            'barcode': null,
          },
        ],
      );
      expect(
        await db.query(
          'packs',
          columns: ['id', 'name', 'price', 'units', 'barcode'],
        ),
        [
          {
            'id': 8,
            'name': 'Pack feria',
            'price': 20.0,
            'units': 2,
            'barcode': null,
          },
        ],
      );
      expect(
        await db.query(
          'pack_items',
          columns: ['pack_id', 'product_id', 'quantity'],
        ),
        [
          {'pack_id': 8, 'product_id': 41, 'quantity': 2},
        ],
      );
      expect(
        await db.query(
          'sales',
          columns: ['id', 'date', 'total_amount', 'hidden'],
        ),
        [
          {'id': 17, 'date': '2025-05-01', 'total_amount': 25.0, 'hidden': 0},
        ],
      );
      expect(
        await db.query(
          'sale_items',
          columns: [
            'id',
            'sale_id',
            'product_id',
            'quantity',
            'historical_price',
            'unit_cost',
          ],
        ),
        [
          {
            'id': 23,
            'sale_id': 17,
            'product_id': 41,
            'quantity': 2,
            'historical_price': 12.5,
            'unit_cost': 4.25,
          },
        ],
      );

      final productIndexes = await db.rawQuery('PRAGMA index_list(products)');
      final packIndexes = await db.rawQuery('PRAGMA index_list(packs)');
      expect(
        productIndexes.map((index) => index['name']),
        contains('idx_products_barcode'),
      );
      expect(
        packIndexes.map((index) => index['name']),
        contains('idx_packs_barcode'),
      );
    } finally {
      await db?.close();
      await directory.delete(recursive: true);
    }
  });
}
