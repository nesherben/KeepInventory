import 'dart:typed_data'; // 💡 IMPORTANTE: Necesario para Uint8List

import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../history/data/history_recorder.dart';
import '../../../history/domain/change_entry.dart';
import '../../domain/pack.dart';

class PackLocalDatasource {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Database> get db async => await _databaseHelper.database;

  Future<List<Pack>> getPacks() async {
    final database = await db;
    // Los packs borrados siguen en la BD (para los tickets) pero no se listan
    final packMaps = await database.query('packs', where: 'is_active = 1');
    List<Pack> packs = [];

    for (var pMap in packMaps) {
      final packId = pMap['id'] as int;

      final itemsResult = await database.rawQuery(
        '''
        SELECT pi.product_id, pi.quantity, pr.name as product_name
        FROM pack_items pi
        JOIN products pr ON pi.product_id = pr.id
        WHERE pi.pack_id = ?
      ''',
        [packId],
      );

      List<PackItem> items = itemsResult
          .map(
            (iMap) => PackItem(
              productId: iMap['product_id'] as int,
              productName: iMap['product_name'] as String?,
              quantity: iMap['quantity'] as int,
            ),
          )
          .toList();

      packs.add(
        Pack(
          id: packId,
          name: pMap['name'] as String,
          price: (pMap['price'] as num).toDouble(),
          units: pMap['units'] as int? ?? 1,
          imagePath: pMap['image_path'] as String?,
          imageBytes:
              pMap['image_bytes']
                  as Uint8List?, // 💡 ¡AÑADIDO AQUÍ: Lee el BLOB!
          items: items,
          barcode: pMap['barcode'] as String?,
        ),
      );
    }

    return packs;
  }

  Future<void> createPack(Pack pack) async {
    final database = await db;
    await database.transaction((txn) async {
      // 1. Insertar pack principal incluyendo image_bytes
      final packId = await txn.insert('packs', {
        'name': pack.name,
        'price': pack.price,
        'units': pack.units,
        'image_path': pack.imagePath,
        'image_bytes': pack.imageBytes, // 💡 ¡AÑADIDO AQUÍ: Guarda el BLOB!
        'barcode': pack.barcode,
      });

      // 2. Insertar componentes y descontar del inventario principal
      for (var item in pack.items) {
        await txn.insert('pack_items', {
          'pack_id': packId,
          'product_id': item.productId,
          'quantity': item.quantity,
        });

        final totalDeduction = item.quantity * pack.units;
        await txn.rawUpdate(
          'UPDATE products SET units = units - ? WHERE id = ?',
          [totalDeduction, item.productId],
        );
      }
      await HistoryRecorder.recordCreated(txn, ChangeEntity.pack, packId);
    });
  }

  Future<void> updatePack(Pack oldPack, Pack newPack) async {
    final database = await db;
    await database.transaction((txn) async {
      final before = oldPack.id == null
          ? null
          : await HistoryRecorder.snapshot(txn, ChangeEntity.pack, oldPack.id!);
      // 1. Devolver el stock antiguo al inventario principal
      for (var oldItem in oldPack.items) {
        final totalReturn = oldItem.quantity * oldPack.units;
        await txn.rawUpdate(
          'UPDATE products SET units = units + ? WHERE id = ?',
          [totalReturn, oldItem.productId],
        );
      }

      // 2. Borrar relaciones de componentes antiguos
      await txn.delete(
        'pack_items',
        where: 'pack_id = ?',
        whereArgs: [oldPack.id],
      );

      // 3. Actualizar datos, unidades e image_bytes del pack
      await txn.update(
        'packs',
        {
          'name': newPack.name,
          'price': newPack.price,
          'units': newPack.units,
          'image_path': newPack.imagePath,
          'image_bytes':
              newPack.imageBytes, // 💡 ¡AÑADIDO AQUÍ: Actualiza el BLOB!
          'barcode': newPack.barcode,
        },
        where: 'id = ?',
        whereArgs: [oldPack.id],
      );

      // 4. Insertar nuevos componentes y descontar el nuevo stock requerido
      for (var newItem in newPack.items) {
        await txn.insert('pack_items', {
          'pack_id': oldPack.id,
          'product_id': newItem.productId,
          'quantity': newItem.quantity,
        });

        final totalDeduction = newItem.quantity * newPack.units;
        await txn.rawUpdate(
          'UPDATE products SET units = units - ? WHERE id = ?',
          [totalDeduction, newItem.productId],
        );
      }
      if (oldPack.id != null) {
        await HistoryRecorder.recordUpdated(
          txn,
          ChangeEntity.pack,
          oldPack.id!,
          before: before,
        );
      }
    });
  }

  Future<void> deletePack(Pack pack) async {
    final database = await db;
    await database.transaction((txn) async {
      final before = pack.id == null
          ? null
          : await HistoryRecorder.snapshot(txn, ChangeEntity.pack, pack.id!);
      // Unidades reales en la BD: si el pack ya estaba borrado (doble toque,
      // lista sin refrescar) no se devuelve stock dos veces
      final rows = await txn.query(
        'packs',
        columns: ['units'],
        where: 'id = ? AND is_active = 1',
        whereArgs: [pack.id],
      );
      if (rows.isEmpty) return;
      final packUnits = rows.first['units'] as int? ?? 0;
      // Devolver los componentes no vendidos al almacén principal
      for (var item in pack.items) {
        final totalReturn = item.quantity * packUnits;
        await txn.rawUpdate(
          'UPDATE products SET units = units + ? WHERE id = ?',
          [totalReturn, item.productId],
        );
      }
      // Borrado lógico: ventas, devoluciones y beneficio conservan el pack
      await txn.update(
        'packs',
        {'is_active': 0, 'units': 0},
        where: 'id = ?',
        whereArgs: [pack.id],
      );
      if (pack.id != null) {
        await HistoryRecorder.recordDeleted(
          txn,
          ChangeEntity.pack,
          pack.id!,
          before: before,
        );
      }
    });
  }
}
