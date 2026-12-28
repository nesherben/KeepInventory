import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_migration_runner.dart';
import 'package:keepinventory/core/database/database_schema_creator.dart';

void main() {
  group('DatabaseMigrationRunner', () {
    const paymentMethodAlter =
        'ALTER TABLE sales ADD COLUMN payment_method TEXT';
    const categoryStatements = [
      DatabaseSchemaCreator.categoriesTable,
      DatabaseMigrationRunner.productCategoryAlter,
      DatabaseMigrationRunner.slotCategoryAlter,
      DatabaseSchemaCreator.saleRefundsTable,
      DatabaseMigrationRunner.saleAdjustmentAlter,
      DatabaseMigrationRunner.packActivityAlter,
      ...DatabaseMigrationRunner.manualDiscountAlters,
      ...DatabaseSchemaCreator.changeLogStatements,
      DatabaseMigrationRunner.saleHiddenAlter,
      ...DatabaseMigrationRunner.saleCostAlters,
      ...DatabaseMigrationRunner.saleCostBackfill,
      ...DatabaseMigrationRunner.barcodeStatements,
      ...DatabaseMigrationRunner.serviceStatements,
    ];
    const fairStatements = [
      DatabaseSchemaCreator.fairsTable,
      DatabaseMigrationRunner.seedFairsFromSales,
      ...categoryStatements,
    ];
    final comboStatements = [
      ...DatabaseSchemaCreator.comboTables,
      DatabaseMigrationRunner.saleComboColumnAlter,
      DatabaseSchemaCreator.metaTable,
      ...fairStatements,
    ];

    test(
      'runs only image blob and payment migrations for version 10',
      () async {
        final statements = <String>[];

        await DatabaseMigrationRunner.upgrade(
          oldVersion: 10,
          execute: (sql) async => statements.add(sql),
          query: (_) async => [],
        );

        expect(statements, [
          'ALTER TABLE products ADD COLUMN image_bytes BLOB',
          'ALTER TABLE packs ADD COLUMN image_bytes BLOB',
          paymentMethodAlter,
          ...comboStatements,
        ]);
      },
    );

    test('runs only the payment method migration for version 11', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 11,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [paymentMethodAlter, ...comboStatements]);
    });

    test('runs only the combo migration for version 12', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 12,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, comboStatements);
    });

    test('runs only the app meta migration for version 13', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 13,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [DatabaseSchemaCreator.metaTable, ...fairStatements]);
    });

    test('creates and seeds the fairs catalog from version 14', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 14,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, fairStatements);
    });

    test('adds categories from version 15', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 15,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, categoryStatements);
    });

    test('adds sale refunds from version 16', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 16,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [
        DatabaseSchemaCreator.saleRefundsTable,
        DatabaseMigrationRunner.saleAdjustmentAlter,
        DatabaseMigrationRunner.packActivityAlter,
        ...DatabaseMigrationRunner.manualDiscountAlters,
        ...DatabaseSchemaCreator.changeLogStatements,
        DatabaseMigrationRunner.saleHiddenAlter,
        ...DatabaseMigrationRunner.saleCostAlters,
        ...DatabaseMigrationRunner.saleCostBackfill,
        ...DatabaseMigrationRunner.barcodeStatements,
        ...DatabaseMigrationRunner.serviceStatements,
      ]);
    });

    test('adds the sale adjustment factor from version 17', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 17,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [
        DatabaseMigrationRunner.saleAdjustmentAlter,
        DatabaseMigrationRunner.packActivityAlter,
        ...DatabaseMigrationRunner.manualDiscountAlters,
        ...DatabaseSchemaCreator.changeLogStatements,
        DatabaseMigrationRunner.saleHiddenAlter,
        ...DatabaseMigrationRunner.saleCostAlters,
        ...DatabaseMigrationRunner.saleCostBackfill,
        ...DatabaseMigrationRunner.barcodeStatements,
        ...DatabaseMigrationRunner.serviceStatements,
      ]);
    });

    test('adds pack soft delete from version 18', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 18,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [
        DatabaseMigrationRunner.packActivityAlter,
        ...DatabaseMigrationRunner.manualDiscountAlters,
        ...DatabaseSchemaCreator.changeLogStatements,
        DatabaseMigrationRunner.saleHiddenAlter,
        ...DatabaseMigrationRunner.saleCostAlters,
        ...DatabaseMigrationRunner.saleCostBackfill,
        ...DatabaseMigrationRunner.barcodeStatements,
        ...DatabaseMigrationRunner.serviceStatements,
      ]);
    });

    test('adds manual line discounts from version 19', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 19,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [
        ...DatabaseMigrationRunner.manualDiscountAlters,
        ...DatabaseSchemaCreator.changeLogStatements,
        DatabaseMigrationRunner.saleHiddenAlter,
        ...DatabaseMigrationRunner.saleCostAlters,
        ...DatabaseMigrationRunner.saleCostBackfill,
        ...DatabaseMigrationRunner.barcodeStatements,
        ...DatabaseMigrationRunner.serviceStatements,
      ]);
    });

    test('ignores manual discount columns already existing', () async {
      await DatabaseMigrationRunner.upgrade(
        oldVersion: 19,
        execute: (sql) async {
          if (sql.startsWith('ALTER')) {
            throw StateError('duplicate column name');
          }
        },
        query: (_) async => [],
      );
    });

    test('adds the change log and hidden tickets from version 20', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 20,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [
        ...DatabaseSchemaCreator.changeLogStatements,
        DatabaseMigrationRunner.saleHiddenAlter,
        ...DatabaseMigrationRunner.saleCostAlters,
        ...DatabaseMigrationRunner.saleCostBackfill,
        ...DatabaseMigrationRunner.barcodeStatements,
        ...DatabaseMigrationRunner.serviceStatements,
      ]);
    });

    test('adds only hidden tickets from version 21', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 21,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [
        DatabaseMigrationRunner.saleHiddenAlter,
        ...DatabaseMigrationRunner.saleCostAlters,
        ...DatabaseMigrationRunner.saleCostBackfill,
        ...DatabaseMigrationRunner.barcodeStatements,
        ...DatabaseMigrationRunner.serviceStatements,
      ]);
    });

    test('ignores hidden column already existing', () async {
      await DatabaseMigrationRunner.upgrade(
        oldVersion: 21,
        execute: (sql) async {
          if (sql.startsWith('ALTER')) {
            throw StateError('duplicate column name');
          }
        },
        query: (_) async => [],
      );
    });

    test('rethrows other errors adding hidden tickets', () async {
      expect(
        () => DatabaseMigrationRunner.upgrade(
          oldVersion: 21,
          execute: (_) async => throw StateError('disk I/O error'),
          query: (_) async => [],
        ),
        throwsStateError,
      );
    });

    test('adds barcodes and services from version 23', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 23,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, [
        ...DatabaseMigrationRunner.barcodeStatements,
        ...DatabaseMigrationRunner.serviceStatements,
      ]);
    });

    test('ignores barcode columns already existing', () async {
      final statements = <String>[];
      await DatabaseMigrationRunner.upgrade(
        oldVersion: 23,
        execute: (sql) async {
          if (sql.startsWith('ALTER')) {
            throw StateError('duplicate column name');
          }
          statements.add(sql);
        },
        query: (_) async => [],
      );
      expect(statements, DatabaseSchemaCreator.barcodeIndexes);
    });

    test('adds only the service marks from version 24', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 24,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, DatabaseMigrationRunner.serviceStatements);
    });

    test('service marks ignore only an existing column', () async {
      Future<void> run(String message) => DatabaseMigrationRunner.upgrade(
        oldVersion: 24,
        execute: (_) async => throw StateError(message),
        query: (_) async => [],
      );
      await run('duplicate column name: is_service');
      await expectLater(run('disk I/O error'), throwsStateError);
    });

    test('runs nothing for version 25', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 25,
        execute: (sql) async => statements.add(sql),
        query: (_) async => [],
      );

      expect(statements, isEmpty);
    });

    test('ignores payment column already existing', () async {
      await DatabaseMigrationRunner.upgrade(
        oldVersion: 11,
        execute: (sql) async {
          if (sql.startsWith('ALTER')) {
            throw StateError('duplicate column name');
          }
        },
        query: (_) async => [],
      );
    });

    test('skips the fair-name alter when the column already exists', () async {
      final statements = <String>[];
      final queries = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 3,
        execute: (sql) async => statements.add(sql),
        query: (sql) async {
          queries.add(sql);
          return [
            <String, Object?>{'name': 'fair_name'},
          ];
        },
      );

      expect(queries, ['PRAGMA table_info(sales)']);
      expect(
        statements,
        isNot(contains('ALTER TABLE sales ADD COLUMN fair_name TEXT')),
      );
    });

    test('attempts the fair-name alter if column inspection fails', () async {
      final statements = <String>[];

      await DatabaseMigrationRunner.upgrade(
        oldVersion: 3,
        execute: (sql) async => statements.add(sql),
        query: (_) async => throw StateError('metadata unavailable'),
      );

      expect(
        statements,
        contains('ALTER TABLE sales ADD COLUMN fair_name TEXT'),
      );
    });

    test(
      'runs repair and image migrations when upgrading from version 9',
      () async {
        final statements = <String>[];

        await DatabaseMigrationRunner.upgrade(
          oldVersion: 9,
          execute: (sql) async => statements.add(sql),
          query: (_) async => [],
        );

        expect(
          statements,
          containsAll([
            'ALTER TABLE sale_items ADD COLUMN promo_type TEXT',
            'ALTER TABLE sale_items ADD COLUMN promo_threshold INTEGER',
            'ALTER TABLE sale_items ADD COLUMN promo_discount REAL',
            'ALTER TABLE products ADD COLUMN image_bytes BLOB',
            'ALTER TABLE packs ADD COLUMN image_bytes BLOB',
          ]),
        );
      },
    );
  });
}
