import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/features/sales/data/datasources/sale_local_datasource.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// SALES-011 y SALES-028: la feria de cada ticket en la base de datos
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final source = SaleLocalDatasource();

  setUp(() async {
    PackageInfo.setMockInitialValues(
      appName: 'KeepInventory',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final dir = await Directory.systemTemp.createTemp('ki_fair');
    await databaseFactory.setDatabasesPath(dir.path);
    addTearDown(() async {
      await DatabaseHelper.instance.close();
      await dir.delete(recursive: true);
    });
    final db = await DatabaseHelper.instance.database;
    for (final (id, day, fair) in [
      (1, '23', 'Mercado'),
      (2, '23', null),
      (3, '23', ''),
      (4, '22', null),
    ]) {
      await db.insert('sales', {
        'id': id,
        'date': '2026-12-${day}T10:00:00.000',
        'total_amount': 10.0,
        'fair_name': fair,
        'payment_method': 'cash',
      });
    }
  });

  Future<Map<int, String?>> fairs() async => {
    for (final s in await source.getSales()) s.id!: s.fairName,
  };

  test(
    'agrupar un día no toca los tickets que ya están en otra feria',
    () async {
      await source.updateFairNameForDate('2026-12-23', 'Salón');
      expect(await fairs(), {1: 'Mercado', 2: 'Salón', 3: 'Salón', 4: null});
    },
  );

  test('cambiar la feria de un ticket no toca los demás', () async {
    final db = await DatabaseHelper.instance.database;
    final before = await db.query('sales', orderBy: 'id');

    await source.setSaleFair(2, 'Mercado');
    expect(await fairs(), {1: 'Mercado', 2: 'Mercado', 3: '', 4: null});

    // Crear una nueva: entra en el catálogo
    await source.setSaleFair(1, 'Salón');
    expect(await fairs(), {1: 'Salón', 2: 'Mercado', 3: '', 4: null});
    expect(await source.getAvailableFairs(), ['Mercado', 'Salón']);

    // Quitarla: la feria sigue en el catálogo aunque se quede vacía
    await source.setSaleFair(1, null);
    expect((await fairs())[1], isNull);
    expect(await source.getAvailableFairs(), contains('Salón'));

    // Solo cambió la feria
    final after = await db.query('sales', orderBy: 'id');
    for (var i = 0; i < after.length; i++) {
      expect(
        {...after[i]}..remove('fair_name'),
        {...before[i]}..remove('fair_name'),
      );
    }
  });
}
