import 'database_schema_creator.dart';

typedef DatabaseSqlExecutor = Future<void> Function(String sql);
typedef DatabaseMetadataQuery = Future<List<Map<String, Object?>>> Function(
  String sql,
);

/// Migraciones del esquema, una por versión; todas se pueden repetir sin daño.
class DatabaseMigrationRunner {
  const DatabaseMigrationRunner._();

  static Future<void> upgrade({
    required int oldVersion,
    required DatabaseSqlExecutor execute,
    required DatabaseMetadataQuery query,
  }) async {
    await _upgradePromotions(oldVersion, execute);
    await _upgradeProductActivity(oldVersion, execute);
    await _upgradeFairNames(oldVersion, execute, query);
    await _upgradePacks(oldVersion, execute);
    await _upgradeSalePacks(oldVersion, execute);
    await _upgradePackUnits(oldVersion, execute);
    await _upgradeRefundDetails(oldVersion, execute);
    await _repairPromotionDetails(oldVersion, execute);
    await _upgradeImageBlobs(oldVersion, execute);
    await _upgradePaymentMethod(oldVersion, execute);
    await _upgradeCombos(oldVersion, execute);
    await _upgradeAppMeta(oldVersion, execute);
    await _upgradeFairsCatalog(oldVersion, execute);
    await _upgradeCategories(oldVersion, execute);
    await _upgradeSaleRefunds(oldVersion, execute);
    await _upgradeSaleAdjustment(oldVersion, execute);
    await _upgradePackActivity(oldVersion, execute);
    await _upgradeManualDiscounts(oldVersion, execute);
    await _upgradeChangeLog(oldVersion, execute);
    await _upgradeSaleHidden(oldVersion, execute);
    await _upgradeSaleCost(oldVersion, execute);
    await _upgradeBarcodes(oldVersion, execute);
    await _upgradeServices(oldVersion, execute);
  }

  /// v25: servicios, artículos sin stock (INV-016), y su marca congelada en
  /// cada línea vendida (SALES-030). Lo que ya había son productos.
  static Future<void> _upgradeServices(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 25) return;
    for (final sql in serviceStatements) {
      try {
        await execute(sql);
      } catch (error) {
        if (!error.toString().toLowerCase().contains('duplicate column')) {
          rethrow;
        }
      }
    }
  }

  static const serviceStatements = [
    'ALTER TABLE products ADD COLUMN is_service INTEGER NOT NULL DEFAULT 0',
    'ALTER TABLE sale_items ADD COLUMN is_service INTEGER NOT NULL DEFAULT 0',
    'ALTER TABLE pack_items ADD COLUMN unstocked INTEGER NOT NULL DEFAULT 0',
  ];

  /// v24: código de barras opcional de productos y packs (INV-015).
  static Future<void> _upgradeBarcodes(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 24) return;
    for (final sql in barcodeAlters) {
      try {
        await execute(sql);
      } catch (error) {
        if (!error.toString().toLowerCase().contains('duplicate column')) {
          rethrow;
        }
      }
    }
    for (final sql in DatabaseSchemaCreator.barcodeIndexes) {
      await execute(sql);
    }
  }

  static const barcodeAlters = [
    'ALTER TABLE products ADD COLUMN barcode TEXT',
    'ALTER TABLE packs ADD COLUMN barcode TEXT',
  ];

  static const barcodeStatements = [
    ...barcodeAlters,
    ...DatabaseSchemaCreator.barcodeIndexes,
  ];

  /// v23: coste guardado en cada línea vendida (SALES-024). Las ventas de
  /// antes se rellenan con el coste actual, que es lo que ya se veía.
  static Future<void> _upgradeSaleCost(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 23) return;
    for (final sql in saleCostAlters) {
      try {
        await execute(sql);
      } catch (error) {
        if (!error.toString().toLowerCase().contains('duplicate column')) {
          rethrow;
        }
      }
    }
    for (final sql in saleCostBackfill) {
      await execute(sql);
    }
  }

  static const saleCostAlters = [
    'ALTER TABLE sale_items ADD COLUMN unit_cost REAL',
    'ALTER TABLE sale_packs ADD COLUMN unit_cost REAL',
  ];

  static const saleCostBackfill = [
    'UPDATE sale_items SET unit_cost = COALESCE('
        '(SELECT cost FROM products WHERE products.id = sale_items.product_id), 0) '
        'WHERE unit_cost IS NULL',
    'UPDATE sale_packs SET unit_cost = COALESCE('
        '(SELECT SUM(p.cost * pi.quantity) FROM pack_items pi '
        'JOIN products p ON p.id = pi.product_id '
        'WHERE pi.pack_id = sale_packs.pack_id), 0) '
        'WHERE unit_cost IS NULL',
  ];

  /// v22: tickets ocultos en el historial (0 = visible; siguen contando).
  static Future<void> _upgradeSaleHidden(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 22) return;
    try {
      await execute(saleHiddenAlter);
    } catch (error) {
      if (!error.toString().toLowerCase().contains('duplicate column')) {
        rethrow;
      }
    }
  }

  static const saleHiddenAlter =
      'ALTER TABLE sales ADD COLUMN hidden INTEGER NOT NULL DEFAULT 0';

  /// v21: historial de cambios de configuración. Solo se crea la tabla: no se
  /// escribe nada (el historial empieza vacío en una BD migrada).
  static Future<void> _upgradeChangeLog(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 21) return;
    for (final sql in DatabaseSchemaCreator.changeLogStatements) {
      await execute(sql);
    }
  }

  /// v20: descuento manual por línea de venta (NULL = sin descuento).
  static Future<void> _upgradeManualDiscounts(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 20) return;
    for (final sql in manualDiscountAlters) {
      try {
        await execute(sql);
      } catch (error) {
        if (!error.toString().toLowerCase().contains('duplicate column')) {
          rethrow;
        }
      }
    }
  }

  static const manualDiscountAlters = [
    'ALTER TABLE sale_items ADD COLUMN manual_discount_type TEXT',
    'ALTER TABLE sale_items ADD COLUMN manual_discount_value REAL',
  ];

  /// v19: borrado lógico de packs (los tickets antiguos conservan su pack).
  static Future<void> _upgradePackActivity(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 19) return;
    try {
      await execute(packActivityAlter);
    } catch (error) {
      if (!error.toString().toLowerCase().contains('duplicate column')) {
        rethrow;
      }
    }
  }

  static const packActivityAlter =
      'ALTER TABLE packs ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1';

  /// v17: historial de devoluciones parciales por venta.
  static Future<void> _upgradeSaleRefunds(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 17) return;
    await execute(DatabaseSchemaCreator.saleRefundsTable);
  }

  /// v18: factor global aplicado al total y conservado en devoluciones.
  static Future<void> _upgradeSaleAdjustment(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 18) return;
    try {
      await execute(saleAdjustmentAlter);
    } catch (error) {
      if (!error.toString().toLowerCase().contains('duplicate column')) {
        rethrow;
      }
    }
  }

  static const saleAdjustmentAlter =
      'ALTER TABLE sales ADD COLUMN adjustment_factor REAL NOT NULL DEFAULT 1.0';

  static const productCategoryAlter =
      'ALTER TABLE products ADD COLUMN category_id INTEGER '
      'REFERENCES categories (id) ON DELETE SET NULL';
  static const slotCategoryAlter =
      'ALTER TABLE combo_slots ADD COLUMN category_id INTEGER '
      'REFERENCES categories (id) ON DELETE CASCADE';

  /// v16: categorías de producto y huecos de combo por categoría.
  static Future<void> _upgradeCategories(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 16) return;
    await execute(DatabaseSchemaCreator.categoriesTable);
    try {
      await execute(productCategoryAlter);
    } catch (_) {}
    try {
      await execute(slotCategoryAlter);
    } catch (_) {}
  }

  static const seedFairsFromSales = '''
      INSERT OR IGNORE INTO fairs (name)
      SELECT DISTINCT TRIM(fair_name) FROM sales
      WHERE fair_name IS NOT NULL AND TRIM(fair_name) != ''
    ''';

  /// v15: catálogo de ferias, relleno con las que ya usan las ventas.
  static Future<void> _upgradeFairsCatalog(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 15) return;
    await execute(DatabaseSchemaCreator.fairsTable);
    await execute(seedFairsFromSales);
  }

  /// v14: tabla de metadatos (versión de la app que escribió el archivo).
  static Future<void> _upgradeAppMeta(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 14) return;
    await execute(DatabaseSchemaCreator.metaTable);
  }

  static const saleComboColumnAlter =
      'ALTER TABLE sale_items ADD COLUMN sale_combo_id INTEGER';

  /// v13: combos. Las ventas existentes quedan sin combo (NULL).
  static Future<void> _upgradeCombos(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 13) return;

    for (final sql in DatabaseSchemaCreator.comboTables) {
      await execute(sql);
    }
    try {
      await execute(saleComboColumnAlter);
    } catch (_) {}
  }

  /// v12: método de pago por venta. Las ventas existentes quedan en NULL ("sin especificar").
  static Future<void> _upgradePaymentMethod(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 12) return;

    try {
      await execute('ALTER TABLE sales ADD COLUMN payment_method TEXT');
    } catch (_) {}
  }

  static Future<void> _upgradePromotions(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 2) return;

    await execute('''
      CREATE TABLE IF NOT EXISTS promotions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        threshold INTEGER NOT NULL,
        discount_value REAL NOT NULL
      )
    ''');
    await execute(
      'ALTER TABLE products ADD COLUMN promotion_id INTEGER REFERENCES promotions(id) ON DELETE SET NULL',
    );
  }

  static Future<void> _upgradeProductActivity(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 3) return;
    await execute(
      'ALTER TABLE products ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1',
    );
  }

  static Future<void> _upgradeFairNames(
    int oldVersion,
    DatabaseSqlExecutor execute,
    DatabaseMetadataQuery query,
  ) async {
    if (oldVersion >= 4) return;

    try {
      final columns = await query('PRAGMA table_info(sales)');
      final hasFairName = columns.any(
        (column) => column['name'] == 'fair_name',
      );
      if (!hasFairName) {
        await execute('ALTER TABLE sales ADD COLUMN fair_name TEXT');
      }
    } catch (_) {
      try {
        await execute('ALTER TABLE sales ADD COLUMN fair_name TEXT');
      } catch (_) {}
    }
  }

  static Future<void> _upgradePacks(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 5) return;

    await execute('''
      CREATE TABLE IF NOT EXISTS packs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        image_path TEXT
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS pack_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pack_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (pack_id) REFERENCES packs (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE RESTRICT
      )
    ''');
  }

  static Future<void> _upgradeSalePacks(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 6) return;

    await execute('''
      CREATE TABLE IF NOT EXISTS sale_packs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        pack_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        historical_price REAL NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales (id) ON DELETE CASCADE,
        FOREIGN KEY (pack_id) REFERENCES packs (id) ON DELETE CASCADE
      )
    ''');
  }

  static Future<void> _upgradePackUnits(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 7) return;
    try {
      await execute(
        'ALTER TABLE packs ADD COLUMN units INTEGER NOT NULL DEFAULT 1',
      );
    } catch (_) {}
  }

  static Future<void> _upgradeRefundDetails(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 8) return;

    try {
      await execute(
        'ALTER TABLE sale_items ADD COLUMN original_price REAL DEFAULT 0.0',
      );
    } catch (_) {}

    try {
      await execute('ALTER TABLE sale_items ADD COLUMN promotion_id INTEGER');
    } catch (_) {}
  }

  static Future<void> _repairPromotionDetails(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion < 9) {
      try {
        await execute('ALTER TABLE sale_items ADD COLUMN promo_type TEXT');
        await execute(
          'ALTER TABLE sale_items ADD COLUMN promo_threshold INTEGER',
        );
        await execute('ALTER TABLE sale_items ADD COLUMN promo_discount REAL');
      } catch (_) {}
    }

    if (oldVersion < 10) {
      try {
        await execute('ALTER TABLE sale_items ADD COLUMN promo_type TEXT');
      } catch (_) {}

      try {
        await execute(
          'ALTER TABLE sale_items ADD COLUMN promo_threshold INTEGER',
        );
      } catch (_) {}

      try {
        await execute('ALTER TABLE sale_items ADD COLUMN promo_discount REAL');
      } catch (_) {}
    }
  }

  static Future<void> _upgradeImageBlobs(
    int oldVersion,
    DatabaseSqlExecutor execute,
  ) async {
    if (oldVersion >= 11) return;

    try {
      await execute('ALTER TABLE products ADD COLUMN image_bytes BLOB');
    } catch (_) {}

    try {
      await execute('ALTER TABLE packs ADD COLUMN image_bytes BLOB');
    } catch (_) {}
  }
}
