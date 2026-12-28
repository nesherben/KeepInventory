import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../promotions/domain/combo.dart';
import '../../../promotions/domain/promotion.dart';
import '../../domain/insufficient_stock_exception.dart';
import '../../domain/sale.dart';
import '../../domain/sale_refund_calculator.dart';
import '../../../packs/data/pack_stock.dart';
import '../../domain/stale_sale_exception.dart';

/// Ventas, devoluciones y ferias en SQLite. Todo lo que toca stock o dinero va
/// en una transacción.
class SaleLocalDatasource {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Database> get db async => await _databaseHelper.database;

  /// Devuelve [quantity] packs al stock. Si el pack fue borrado (oculto) sus
  /// unidades no se acumulan invisibles: los componentes vuelven al inventario.
  Future<void> _restockPack(Transaction txn, int packId, int quantity) async {
    final rows = await txn.query(
      'packs',
      columns: ['is_active'],
      where: 'id = ?',
      whereArgs: [packId],
    );
    final active = rows.isEmpty || (rows.first['is_active'] as int? ?? 1) == 1;
    if (active) {
      await txn.rawUpdate('UPDATE packs SET units = units + ? WHERE id = ?', [
        quantity,
        packId,
      ]);
      return;
    }
    await _restockComponents(txn, packId, quantity);
  }

  /// Los componentes de [quantity] packs devueltos vuelven al inventario, como
  /// si el pack volviera montado y se desmontara (PACK-011).
  Future<void> _restockComponents(
    Transaction txn,
    int packId,
    int quantity,
  ) async {
    final rows = await txn.query(
      'packs',
      columns: ['units'],
      where: 'id = ?',
      whereArgs: [packId],
    );
    final units = rows.isEmpty ? 0 : rows.first['units'] as int? ?? 0;
    await PackStock.release(
      txn,
      packId,
      packs: quantity,
      held: units + quantity,
      reactivate: true,
    );
  }

  /// Coste actual de un producto y si es un servicio, para congelarlos en la
  /// línea (SALES-024, SALES-030).
  Future<({double cost, bool isService})> _productNow(
    Transaction txn,
    int productId,
  ) async {
    final rows = await txn.rawQuery(
      'SELECT cost, is_service FROM products WHERE id = ?',
      [productId],
    );
    if (rows.isEmpty) return (cost: 0.0, isService: false);
    return (
      cost: (rows.first['cost'] as num?)?.toDouble() ?? 0,
      isService: rows.first['is_service'] == 1,
    );
  }

  /// Coste actual de un pack: la suma de sus componentes.
  Future<double> _packCost(Transaction txn, int packId) async {
    final rows = await txn.rawQuery(
      'SELECT SUM(p.cost * pi.quantity) AS cost FROM pack_items pi '
      'JOIN products p ON p.id = pi.product_id WHERE pi.pack_id = ?',
      [packId],
    );
    return (rows.first['cost'] as num?)?.toDouble() ?? 0;
  }

  /// Guarda la venta (y descuenta stock); devuelve su id.
  Future<int> processSale(Sale sale) async {
    final database = await db;
    return database.transaction((txn) async {
      final saleId = await txn.insert('sales', {
        'date': sale.date.toIso8601String(),
        'total_amount': sale.totalAmount,
        'adjustment_factor': sale.adjustmentFactor,
        'fair_name': sale.fairName,
        'payment_method': sale.paymentMethod.dbValue,
      });

      // Combos con su definición congelada; los ids de la venta en memoria
      // son provisionales y se traducen a los reales
      final comboIds = <int, int>{};
      for (final combo in sale.combos) {
        final id = await txn.insert('sale_combos', {
          'sale_id': saleId,
          'combo_id': combo.comboId,
          'name': combo.name,
          'price': combo.price,
          'quantity': combo.quantity,
          'definition': combo.asCombo.encodeDefinition(),
        });
        if (combo.id != null) comboIds[combo.id!] = id;
      }

      for (var item in sale.items) {
        final now = await _productNow(txn, item.productId);
        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item.productId,
          'quantity': item.quantity,
          'historical_price': item.historicalPrice,
          'original_price': item.originalPrice,
          'promotion_id': item.promotionId,
          'promo_type': item.promoType,
          'promo_threshold': item.promoThreshold,
          'promo_discount': item.promoDiscount,
          'sale_combo_id': item.saleComboId == null
              ? null
              : comboIds[item.saleComboId],
          'manual_discount_type': item.manualDiscountType?.dbValue,
          'manual_discount_value': item.manualDiscountValue,
          'unit_cost': now.cost,
          'is_service': now.isService ? 1 : 0,
        });
        // Un servicio no tiene stock que descontar (SALES-030)
        if (now.isService) continue;

        // El stock no puede quedar negativo: si ya no alcanza, se deshace la venta
        final updated = await txn.rawUpdate(
          'UPDATE products SET units = units - ? WHERE id = ? AND units >= ?',
          [item.quantity, item.productId, item.quantity],
        );
        if (updated == 0) {
          throw InsufficientStockException(
            await _nameOf(txn, 'products', item.productId) ??
                item.productName ??
                '',
          );
        }
      }

      for (var packItem in sale.packItems) {
        await txn.insert('sale_packs', {
          'sale_id': saleId,
          'pack_id': packItem.packId,
          'quantity': packItem.quantity,
          'historical_price': packItem.historicalPrice,
          'unit_cost': await _packCost(txn, packItem.packId),
        });

        final updated = await txn.rawUpdate(
          'UPDATE packs SET units = units - ? WHERE id = ? AND units >= ?',
          [packItem.quantity, packItem.packId, packItem.quantity],
        );
        if (updated == 0) {
          throw InsufficientStockException(
            await _nameOf(txn, 'packs', packItem.packId) ??
                packItem.packName ??
                '',
          );
        }
      }
      return saleId;
    });
  }

  Future<String?> _nameOf(Transaction txn, String table, int id) async {
    final rows = await txn.query(
      table,
      columns: ['name'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['name'] as String?;
  }

  /// Todas las ventas, la más reciente primero. Cada tabla se lee una vez y
  /// se reparte en memoria: con una consulta por ticket, abrir el historial
  /// de una temporada entera costaba miles de consultas.
  Future<List<Sale>> getSales() async {
    final database = await db;
    // En una transacción: las cinco lecturas ven los mismos datos aunque se
    // cobre o se devuelva algo mientras tanto
    return database.transaction((txn) async {
      final sales = await txn.query('sales', orderBy: 'date DESC');
      if (sales.isEmpty) return <Sale>[];

      final items = _bySale(
        await txn.rawQuery('''
          SELECT si.*, p.name as product_name,
            pr.name AS now_name, pr.type AS now_type,
            pr.threshold AS now_threshold, pr.discount_value AS now_value
          FROM sale_items si
          LEFT JOIN products p ON si.product_id = p.id
          LEFT JOIN promotions pr ON si.promotion_id = pr.id
          ORDER BY si.id
        '''),
        _itemFromRow,
      );
      final packItems = _bySale(
        await txn.rawQuery('''
          SELECT sp.*, p.name as pack_name
          FROM sale_packs sp
          LEFT JOIN packs p ON sp.pack_id = p.id
          ORDER BY sp.id
        '''),
        _packItemFromRow,
      );
      final combos = _bySale(
        await txn.query('sale_combos', orderBy: 'id'),
        _comboFromRow,
      );
      final refunds = _bySale(
        await txn.query('sale_refunds', orderBy: 'date, id'),
        _refundFromRow,
      );

      return [
        for (final row in sales)
          Sale(
            id: row['id'] as int,
            date: DateTime.parse(row['date'] as String),
            totalAmount: (row['total_amount'] as num).toDouble(),
            adjustmentFactor:
                (row['adjustment_factor'] as num?)?.toDouble() ?? 1.0,
            fairName: row['fair_name'] as String?,
            hidden: ((row['hidden'] as num?) ?? 0) == 1,
            items: items[row['id']] ?? [],
            packItems: packItems[row['id']] ?? [],
            paymentMethod: PaymentMethod.fromDb(row['payment_method']),
            combos: combos[row['id']] ?? [],
            refunds: refunds[row['id']] ?? [],
          ),
      ];
    });
  }

  /// Reparte las filas de una tabla por su venta, sin cambiar el orden.
  static Map<int, List<T>> _bySale<T>(
    List<Map<String, Object?>> rows,
    T Function(Map<String, Object?> row) fromRow,
  ) {
    final result = <int, List<T>>{};
    for (final row in rows) {
      result.putIfAbsent(row['sale_id'] as int, () => []).add(fromRow(row));
    }
    return result;
  }

  SaleItem _itemFromRow(Map<String, Object?> row) => SaleItem(
    id: row['id'] as int,
    saleId: row['sale_id'] as int,
    productId: row['product_id'] as int,
    productName: row['product_name'] as String?,
    quantity: row['quantity'] as int,
    historicalPrice: (row['historical_price'] as num).toDouble(),
    originalPrice: _originalPrice(row),
    promotionId: row['promotion_id'] as int?,
    promoType: row['promo_type'] as String?,
    promoThreshold: row['promo_threshold'] as int?,
    promoDiscount: (row['promo_discount'] as num?)?.toDouble(),
    currentPromotion: row['now_name'] == null
        ? null
        : Promotion(
            id: row['promotion_id'] as int?,
            name: row['now_name'] as String,
            type: row['now_type'] as String,
            threshold: row['now_threshold'] as int,
            discountValue: (row['now_value'] as num).toDouble(),
          ),
    saleComboId: row['sale_combo_id'] as int?,
    manualDiscountType: ManualDiscountType.fromDb(
      row['manual_discount_type'] as String?,
    ),
    manualDiscountValue: (row['manual_discount_value'] as num?)?.toDouble(),
    unitCost: (row['unit_cost'] as num?)?.toDouble(),
    isService: row['is_service'] == 1,
  );

  SalePackItem _packItemFromRow(Map<String, Object?> row) => SalePackItem(
    id: row['id'] as int?,
    saleId: row['sale_id'] as int,
    packId: row['pack_id'] as int,
    packName: row['pack_name'] as String?,
    quantity: row['quantity'] as int,
    historicalPrice: (row['historical_price'] as num).toDouble(),
    unitCost: (row['unit_cost'] as num?)?.toDouble(),
  );

  SaleCombo _comboFromRow(Map<String, Object?> row) => SaleCombo(
    id: row['id'] as int,
    comboId: row['combo_id'] as int?,
    name: row['name'] as String,
    price: (row['price'] as num).toDouble(),
    quantity: row['quantity'] as int,
    slots: Combo.decodeDefinition(row['definition'] as String?),
  );

  SaleRefund _refundFromRow(Map<String, Object?> row) => SaleRefund(
    date: DateTime.parse(row['date'] as String),
    amount: (row['amount'] as num).toDouble(),
    summary: row['summary'] as String,
  );

  double _originalPrice(Map<String, Object?> itemMap) {
    final historicalPrice = (itemMap['historical_price'] as num).toDouble();
    final originalPrice = (itemMap['original_price'] as num?)?.toDouble();
    if (originalPrice == null || (originalPrice == 0 && historicalPrice > 0)) {
      return historicalPrice;
    }
    return originalPrice;
  }

  Future<void> processPartialRefund({
    required Sale originalSale,
    required Map<SaleItem, int> itemsToRefund,
    required Map<SalePackItem, int> packsToRefund,
    required bool restockAsComponents,
    required double customRefundAmount,
  }) async {
    final database = await db;
    await database.transaction((txn) async {
      await _checkStillRefundable(txn, itemsToRefund, packsToRefund);

      // 0. HUELLA DE LA DEVOLUCIÓN: se ve en el ticket
      final summary = [
        for (final e in itemsToRefund.entries)
          if (e.value > 0) '${e.value}× ${e.key.productName ?? '?'}',
        for (final e in packsToRefund.entries)
          if (e.value > 0) '${e.value}× ${e.key.packName ?? '?'}',
      ].join(', ');
      if (summary.isNotEmpty) {
        await txn.insert('sale_refunds', {
          'sale_id': originalSale.id,
          'date': DateTime.now().toIso8601String(),
          'amount': customRefundAmount,
          'summary': summary,
        });
      }

      // 1. DEVOLUCIÓN DE PRODUCTOS SUELTOS
      for (var entry in itemsToRefund.entries) {
        if (entry.value > 0) {
          // Si el producto se borró, vuelve al inventario con lo devuelto
          // (si no, el stock quedaría invisible), igual que los componentes
          // de un pack borrado. Un servicio no tiene stock que recuperar, ni
          // lo que se vendió como servicio aunque ahora sea un producto
          if (entry.key.isService) continue;
          await txn.rawUpdate(
            'UPDATE products SET units = units + ?, is_active = 1 '
            'WHERE id = ? AND is_service = 0',
            [entry.value, entry.key.productId],
          );
        }
      }

      // 2. DEVOLUCIÓN DE PACKS
      for (var entry in packsToRefund.entries) {
        final refundQty = entry.value;
        final packId = entry.key.packId;

        if (refundQty > 0) {
          if (restockAsComponents) {
            await _restockComponents(txn, packId, refundQty);
          } else {
            await _restockPack(txn, packId, refundQty);
          }
        }
      }

      // 3. LÍNEAS QUE QUEDAN: se recalculan en lógica pura (promociones y
      // combos afectados) y se reescriben para que la suma cuadre
      final remaining = SaleRefundCalculator.remainingAfterRefund(
        sale: originalSale,
        itemsToRefund: itemsToRefund,
      );
      // Las líneas se reescriben: el coste de cada producto se conserva
      final costs = {
        for (final row in await txn.query(
          'sale_items',
          columns: ['product_id', 'unit_cost'],
          where: 'sale_id = ?',
          whereArgs: [originalSale.id],
        ))
          row['product_id'] as int: row['unit_cost'],
      };
      await txn.delete(
        'sale_items',
        where: 'sale_id = ?',
        whereArgs: [originalSale.id],
      );
      await txn.delete(
        'sale_combos',
        where: 'sale_id = ?',
        whereArgs: [originalSale.id],
      );
      for (final combo in remaining.combos) {
        await txn.insert('sale_combos', {
          'id': combo.id,
          'sale_id': originalSale.id,
          'combo_id': combo.comboId,
          'name': combo.name,
          'price': combo.price,
          'quantity': combo.quantity,
          'definition': combo.asCombo.encodeDefinition(),
        });
      }
      for (final item in remaining.items) {
        await txn.insert('sale_items', {
          'sale_id': originalSale.id,
          'product_id': item.productId,
          'quantity': item.quantity,
          'historical_price': item.historicalPrice,
          'original_price': item.originalPrice,
          'promotion_id': item.promotionId,
          'promo_type': item.promoType,
          'promo_threshold': item.promoThreshold,
          'promo_discount': item.promoDiscount,
          'sale_combo_id': item.saleComboId,
          'manual_discount_type': item.manualDiscountType?.dbValue,
          'manual_discount_value': item.manualDiscountValue,
          'unit_cost': costs[item.productId],
          'is_service': item.isService ? 1 : 0,
        });
      }

      // 4. LIMPIEZA DE LA VENTA: SALE_PACKS
      for (var entry in packsToRefund.entries) {
        if (entry.value >= entry.key.quantity) {
          await txn.delete(
            'sale_packs',
            where: 'id = ?',
            whereArgs: [entry.key.id],
          );
        } else if (entry.value > 0) {
          await txn.rawUpdate(
            'UPDATE sale_packs SET quantity = quantity - ? WHERE id = ?',
            [entry.value, entry.key.id],
          );
        }
      }

      // 5. CONTABILIDAD: venta vacía => se conserva con total 0 (y su
      // historial de devoluciones); si no, nuevo total
      final remainingItemRows = await txn.query(
        'sale_items',
        where: 'sale_id = ?',
        whereArgs: [originalSale.id],
      );
      final remainingPackRows = await txn.query(
        'sale_packs',
        where: 'sale_id = ?',
        whereArgs: [originalSale.id],
      );

      if (remainingItemRows.isEmpty && remainingPackRows.isEmpty) {
        await txn.delete(
          'sale_combos',
          where: 'sale_id = ?',
          whereArgs: [originalSale.id],
        );
        // El ticket no desaparece: queda como "reembolsado" con total 0, para
        // que se vea que hubo una venta y su devolución. Con total 0 no cuenta
        // en los ingresos ni en el beneficio.
        await txn.update(
          'sales',
          {'total_amount': 0.0},
          where: 'id = ?',
          whereArgs: [originalSale.id],
        );
        return;
      }

      final newTotalAmount = originalSale.totalAmount - customRefundAmount;
      final remainingBaseAmount =
          remainingItemRows.fold<double>(
            0,
            (total, item) =>
                total +
                (item['historical_price'] as num).toDouble() *
                    (item['quantity'] as int),
          ) +
          remainingPackRows.fold<double>(
            0,
            (total, pack) =>
                total +
                (pack['historical_price'] as num).toDouble() *
                    (pack['quantity'] as int),
          );
      final adjustedTotal = newTotalAmount > 0 ? newTotalAmount : 0.0;
      await txn.update(
        'sales',
        {
          'total_amount': adjustedTotal,
          'adjustment_factor': remainingBaseAmount > 0
              ? adjustedTotal / remainingBaseAmount
              : originalSale.adjustmentFactor,
        },
        where: 'id = ?',
        whereArgs: [originalSale.id],
      );
    });
  }

  /// El ticket tiene que seguir como se veía en pantalla: si sus líneas ya
  /// cambiaron (otra devolución, un doble toque), repetir la operación
  /// repondría el stock dos veces. Lanzar deshace la transacción.
  Future<void> _checkStillRefundable(
    Transaction txn,
    Map<SaleItem, int> items,
    Map<SalePackItem, int> packs,
  ) async {
    Future<void> check(String table, int? lineId, int quantity) async {
      if (quantity <= 0) return;
      final rows = await txn.query(
        table,
        columns: ['quantity'],
        where: 'id = ?',
        whereArgs: [lineId],
      );
      if (rows.isEmpty || (rows.first['quantity'] as int) < quantity) {
        throw const StaleSaleException();
      }
    }

    for (final e in items.entries) {
      await check('sale_items', e.key.id, e.value);
    }
    for (final e in packs.entries) {
      await check('sale_packs', e.key.id, e.value);
    }
  }

  /// Asigna la feria a los tickets de un día que no tienen ninguna: los que
  /// ya están en otra no se tocan (SALES-011).
  Future<void> updateFairNameForDate(
    String datePrefix,
    String? fairName,
  ) async {
    final database = await db;
    await database.transaction((txn) async {
      if (fairName != null) await _ensureFair(txn, fairName);
      await txn.rawUpdate(
        'UPDATE sales SET fair_name = ? WHERE date LIKE ? '
        "AND (fair_name IS NULL OR fair_name = '')",
        [fairName, '$datePrefix%'],
      );
    });
  }

  /// Cambia (o quita, con null) la feria de TODOS los tickets que la tienen,
  /// sean del día que sean. La feria sigue en el catálogo.
  Future<void> reassignFair(String fairName, String? newFairName) async {
    final database = await db;
    await database.transaction((txn) async {
      if (newFairName != null) await _ensureFair(txn, newFairName);
      await txn.rawUpdate(
        'UPDATE sales SET fair_name = ? WHERE fair_name = ?',
        [newFairName, fairName],
      );
    });
  }

  /// Pone un solo ticket en una feria, o lo deja sin ninguna con null
  /// (SALES-028). No toca nada más.
  Future<void> setSaleFair(int saleId, String? fairName) async {
    final database = await db;
    await database.transaction((txn) async {
      if (fairName != null) await _ensureFair(txn, fairName);
      await txn.update(
        'sales',
        {'fair_name': fairName},
        where: 'id = ?',
        whereArgs: [saleId],
      );
    });
  }

  /// Oculta o vuelve a mostrar un ticket. Solo cambia la marca: ni stock,
  /// ni importes, ni historial de cambios (que deja fuera las ventas).
  Future<void> setSaleHidden(int saleId, bool hidden) async {
    final database = await db;
    await database.update(
      'sales',
      {'hidden': hidden ? 1 : 0},
      where: 'id = ?',
      whereArgs: [saleId],
    );
  }

  /// Corrige el método de pago de un ticket (SALES-026). Solo cambia el
  /// registro: ni importes, ni stock, ni devoluciones.
  Future<void> setSalePaymentMethod(int saleId, PaymentMethod method) async {
    final database = await db;
    await database.update(
      'sales',
      {'payment_method': method.dbValue},
      where: 'id = ?',
      whereArgs: [saleId],
    );
  }

  /// Catálogo de ferias (también las que aún no tienen tickets).
  Future<List<String>> getAvailableFairs() async {
    final database = await db;
    final rows = await database.rawQuery(
      'SELECT name FROM fairs ORDER BY name COLLATE NOCASE',
    );
    return rows.map((r) => r['name'] as String).toList();
  }

  Future<int> countSalesForFair(String fairName) async {
    final database = await db;
    final rows = await database.rawQuery(
      'SELECT COUNT(*) AS n FROM sales WHERE fair_name = ?',
      [fairName],
    );
    return (rows.first['n'] as int?) ?? 0;
  }

  /// Quita la feria del catálogo; sus tickets se quedan sin feria (no se
  /// borran).
  Future<void> deleteFair(String fairName) async {
    final database = await db;
    await database.transaction((txn) async {
      await txn.rawUpdate(
        'UPDATE sales SET fair_name = NULL WHERE fair_name = ?',
        [fairName],
      );
      await txn.delete('fairs', where: 'name = ?', whereArgs: [fairName]);
    });
  }

  Future<void> _ensureFair(Transaction txn, String name) => txn.insert(
    'fairs',
    {'name': name.trim()},
    conflictAlgorithm: ConflictAlgorithm.ignore,
  );
}
