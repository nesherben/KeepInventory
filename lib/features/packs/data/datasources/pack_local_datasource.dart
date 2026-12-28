import 'dart:typed_data'; // 💡 IMPORTANTE: Necesario para Uint8List

import 'dart:math' as math;

import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../history/data/history_recorder.dart';
import '../../../history/domain/change_entry.dart';
import '../../domain/pack.dart';
import '../pack_stock.dart';

class PackLocalDatasource {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Database> get db async => await _databaseHelper.database;

  Future<List<Pack>> getPacks() async {
    final database = await db;
    // Los packs borrados siguen en la BD (para los tickets) pero no se listan
    final packMaps = await database.query('packs', where: 'is_active = 1');
    if (packMaps.isEmpty) return [];

    // Todos los componentes de una vez, no una consulta por pack
    final itemRows = await database.rawQuery('''
      SELECT pi.pack_id, pi.product_id, pi.quantity, pr.name as product_name,
             pr.cost as product_cost
      FROM pack_items pi
      JOIN products pr ON pi.product_id = pr.id
      ORDER BY pi.id
    ''');
    final itemsByPack = <int, List<PackItem>>{};
    for (final row in itemRows) {
      itemsByPack
          .putIfAbsent(row['pack_id'] as int, () => [])
          .add(
            PackItem(
              productId: row['product_id'] as int,
              productName: row['product_name'] as String?,
              quantity: row['quantity'] as int,
              unitCost: (row['product_cost'] as num).toDouble(),
            ),
          );
    }

    final packs = <Pack>[];
    for (final pMap in packMaps) {
      final packId = pMap['id'] as int;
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
          items: itemsByPack[packId] ?? [],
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
          'UPDATE products SET units = units - ? '
          'WHERE id = ? AND is_service = 0',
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
      // 1. Devolver el stock antiguo al inventario principal. Con lo que hay en
      // la BD, no con [oldPack]: si la pantalla iba atrasada (doble toque, una
      // venta de por medio) se devolvería de más o de menos
      final stored = await txn.query(
        'packs',
        columns: ['units'],
        where: 'id = ?',
        whereArgs: [oldPack.id],
      );
      final storedUnits = stored.isEmpty
          ? 0
          : stored.first['units'] as int? ?? 0;
      final unstocked = <int, int>{};
      for (final item in await PackStock.componentsOf(txn, oldPack.id)) {
        final held = item.quantity * storedUnits;
        // Si de este componente no cambia nada, su cuenta se queda igual
        final same =
            newPack.units == storedUnits &&
            newPack.items.any(
              (i) =>
                  i.productId == item.productId && i.quantity == item.quantity,
            );
        final free = same ? item.unstocked : math.min(item.unstocked, held);
        unstocked[item.productId] = free;
        await txn.rawUpdate(
          'UPDATE products SET units = units + ? '
          'WHERE id = ? AND is_service = 0',
          [math.max(0, held - free), item.productId],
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
        final free = unstocked[newItem.productId] ?? 0;
        await txn.insert('pack_items', {
          'pack_id': oldPack.id,
          'product_id': newItem.productId,
          'quantity': newItem.quantity,
          'unstocked': free,
        });

        // Lo que se montó sin gastar stock tampoco se cobra ahora
        final totalDeduction = math.max(
          0,
          newItem.quantity * newPack.units - free,
        );
        await txn.rawUpdate(
          'UPDATE products SET units = units - ? '
          'WHERE id = ? AND is_service = 0',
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

  /// Monta (+1) o desmonta (−1) una unidad con las cantidades de la BD: dos
  /// toques seguidos son dos operaciones, aunque la lista no se haya
  /// recargado (PACK-004). Devuelve false, sin cambiar nada, si no hay
  /// componentes para montar o unidades que desmontar.
  Future<bool> adjustPackUnits(int packId, {required bool assemble}) async {
    final database = await db;
    try {
      return await database.transaction((txn) async {
        final changed = await txn.rawUpdate(
          assemble
              ? 'UPDATE packs SET units = units + 1 '
                    'WHERE id = ? AND is_active = 1'
              : 'UPDATE packs SET units = units - 1 '
                    'WHERE id = ? AND is_active = 1 AND units > 0',
          [packId],
        );
        if (changed == 0) return false;
        final row = await txn.query(
          'packs',
          columns: ['units'],
          where: 'id = ?',
          whereArgs: [packId],
        );
        final units = row.first['units'] as int;
        if (!assemble) {
          await PackStock.release(txn, packId, packs: 1, held: units + 1);
          return true;
        }
        for (final item in await PackStock.componentsOf(txn, packId)) {
          await PackStock.clampTo(txn, item, held: units - 1);
          // Un servicio no limita ni gasta, pero tiene que seguir existiendo
          final taken = await txn.rawUpdate(
            'UPDATE products SET '
            'units = CASE WHEN is_service = 1 THEN 0 ELSE units - ? END '
            'WHERE id = ? AND is_active = 1 AND (is_service = 1 OR units >= ?)',
            [item.quantity, item.productId, item.quantity],
          );
          // Lanzar deshace también lo ya descontado
          if (taken == 0) throw const _MissingComponent();
        }
        return true;
      });
    } on _MissingComponent {
      return false;
    }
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
      await PackStock.release(txn, pack.id!, packs: packUnits, held: packUnits);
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

/// Falta stock de un componente: deshace la transacción de montar un pack.
class _MissingComponent implements Exception {
  const _MissingComponent();
}
