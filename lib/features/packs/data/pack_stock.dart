import 'dart:math' as math;

import 'package:sqflite/sqflite.dart';

/// Componente de un pack, tal como está en la BD.
typedef PackComponent = ({int id, int productId, int quantity, int unstocked});

/// Stock de los componentes encerrados en packs (PACK-004, PACK-011).
///
/// `pack_items.unstocked` cuenta las unidades que se montaron sin gastar stock:
/// el componente era un servicio y después pasó a ser un producto. Esas no se
/// devuelven al inventario, porque nunca salieron de él.
abstract final class PackStock {
  static Future<List<PackComponent>> componentsOf(
    Transaction txn,
    int? packId,
  ) async => [
    for (final row in await txn.query(
      'pack_items',
      columns: ['id', 'product_id', 'quantity', 'unstocked'],
      where: 'pack_id = ?',
      whereArgs: [packId],
    ))
      (
        id: row['id'] as int,
        productId: row['product_id'] as int,
        quantity: row['quantity'] as int,
        unstocked: row['unstocked'] as int? ?? 0,
      ),
  ];

  /// Devuelve al inventario los componentes de [packs] packs, de los [held]
  /// que había contándolos. Primero salen los que sí gastaron stock. Con
  /// [reactivate], un producto borrado vuelve al inventario.
  static Future<void> release(
    Transaction txn,
    int packId, {
    required int packs,
    required int held,
    bool reactivate = false,
  }) async {
    for (final c in await componentsOf(txn, packId)) {
      final total = c.quantity * packs;
      final stocked = math.max(0, c.quantity * held - c.unstocked);
      final returned = math.min(total, stocked);
      await txn.rawUpdate(
        'UPDATE products SET units = units + ?'
        '${reactivate ? ', is_active = 1' : ''} '
        'WHERE id = ? AND is_service = 0',
        [returned, c.productId],
      );
      if (returned == total) continue;
      await _setUnstocked(txn, c, math.max(0, c.unstocked - total + returned));
    }
  }

  /// Antes de montar otro pack: solo siguen sin stock los que quedan montados
  /// ([held]); lo nuevo sí gasta.
  static Future<void> clampTo(
    Transaction txn,
    PackComponent component, {
    required int held,
  }) async {
    final limit = component.quantity * held;
    if (component.unstocked > limit) {
      await _setUnstocked(txn, component, limit);
    }
  }

  /// [productId] deja de ser un servicio: lo que ya hay en packs, montado o
  /// vendido (podría devolverse), no salió del inventario.
  static Future<void> markUnstocked(Transaction txn, int productId) =>
      txn.rawUpdate(
        'UPDATE pack_items SET unstocked = quantity * ('
        'COALESCE((SELECT units FROM packs WHERE id = pack_items.pack_id), 0) '
        '+ COALESCE((SELECT SUM(sp.quantity) FROM sale_packs sp '
        'WHERE sp.pack_id = pack_items.pack_id), 0)) '
        'WHERE product_id = ?',
        [productId],
      );

  static Future<void> _setUnstocked(
    Transaction txn,
    PackComponent component,
    int value,
  ) => txn.update(
    'pack_items',
    {'unstocked': value},
    where: 'id = ?',
    whereArgs: [component.id],
  );
}
