import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/app_version.dart';
import 'package:keepinventory/features/inventory/data/datasources/product_local_datasource.dart';
import 'package:keepinventory/features/inventory/data/product_model.dart';
import 'package:keepinventory/features/packs/data/datasources/pack_local_datasource.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/sales/data/datasources/sale_local_datasource.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// INV-016, SALES-030, PACK-011: un servicio nunca gasta ni recupera stock
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  AppVersion.currentForTesting = '0.0.0-test';

  late Directory tempDir;
  late Database db;
  final sales = SaleLocalDatasource();
  final products = ProductLocalDatasource();
  final packs = PackLocalDatasource();

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('service_stock_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    db = await DatabaseHelper.instance.database;
  });

  setUp(() async {
    for (final table in [
      'sale_refunds',
      'sale_items',
      'sale_packs',
      'sales',
      'pack_items',
      'packs',
      'products',
      'change_log',
    ]) {
      await db.delete(table);
    }
  });

  tearDownAll(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  Future<int> insert(String name, {int units = 0, bool isService = false}) =>
      products.insertProduct(
        ProductModel(
          name: name,
          units: units,
          price: 5,
          cost: 1,
          isService: isService,
        ),
      );
  Future<int> unitsOf(int id) async =>
      (await products.getProductById(id))!.units;

  SaleItem line(int id, int quantity) => SaleItem(
    productId: id,
    productName: 'x',
    quantity: quantity,
    historicalPrice: 5,
    originalPrice: 5,
  );
  Future<Sale> sell(
    List<SaleItem> items, {
    List<SalePackItem> packItems = const [],
  }) async {
    await sales.processSale(
      Sale(
        date: DateTime(2026, 12, 1),
        totalAmount: 5.0 * items.fold(0, (t, i) => t + i.quantity),
        items: items,
        packItems: packItems,
      ),
    );
    return (await sales.getSales()).first;
  }

  Future<void> refund(Sale sale, Map<SaleItem, int> items) =>
      sales.processPartialRefund(
        originalSale: sale,
        itemsToRefund: items,
        packsToRefund: const {},
        restockAsComponents: false,
        customRefundAmount: 5.0 * items.values.fold(0, (t, q) => t + q),
      );

  test('a service is always stored without units', () async {
    final id = await insert('Grabado', units: 9, isService: true);
    expect(await unitsOf(id), 0);

    await products.addUnits(id, 4);
    await products.updateFields(id, {'units': 6});
    expect(await unitsOf(id), 0);

    // El resto de campos sí se guarda
    await products.updateFields(id, {'units': 6, 'price': 7.0});
    expect((await products.getProductById(id))!.price, 7);
    expect(await unitsOf(id), 0);
  });

  test(
    'selling it freezes the mark and cost and only products lose stock',
    () async {
      final service = await insert('Grabado', isService: true);
      final mug = await insert('Taza', units: 5);

      final sale = await sell([line(service, 50), line(mug, 2)]);

      expect(await unitsOf(service), 0);
      expect(await unitsOf(mug), 3);
      expect(sale.items.map((i) => i.isService), [true, false]);
      expect(sale.items.first.unitCost, 1);
    },
  );

  test('a refund gives no stock and keeps the mark on what is left', () async {
    final service = await insert('Grabado', isService: true);
    final sale = await sell([line(service, 3)]);

    await refund(sale, {sale.items.single: 1});

    expect(await unitsOf(service), 0);
    final left = (await sales.getSales()).single;
    expect(left.items.single.quantity, 2);
    expect(left.items.single.isService, isTrue);
    expect(left.totalAmount, 10);
  });

  test(
    'changing the type later neither adds stock nor touches the ticket',
    () async {
      final wasService = await insert('Grabado', isService: true);
      final wasProduct = await insert('Taza', units: 5);
      final sale = await sell([line(wasService, 1), line(wasProduct, 1)]);

      await products.updateProduct(
        ProductModel(id: wasService, name: 'G', units: 8, price: 5, cost: 1),
      );
      await products.updateProduct(
        ProductModel(
          id: wasProduct,
          name: 'T',
          units: 4,
          price: 5,
          cost: 1,
          isService: true,
        ),
      );
      final now = (await sales.getSales()).single;
      expect(now.items.map((i) => i.isService), [true, false]);

      await refund(now, {for (final i in now.items) i: 1});
      expect(await unitsOf(wasService), 8);
      expect(await unitsOf(wasProduct), 0);
      expect(sale.items.length, 2);
    },
  );

  group('packs', () {
    late int service;
    late int mug;
    Pack pack({int? id, int units = 3, List<PackItem>? items}) => Pack(
      id: id,
      name: 'Taza grabada',
      price: 9,
      units: units,
      items:
          items ??
          [
            PackItem(productId: mug, productName: 'Taza', quantity: 1),
            PackItem(productId: service, productName: 'Grabado', quantity: 1),
          ],
    );
    Future<void> check(int mugs) async {
      expect(await unitsOf(mug), mugs);
      expect(await unitsOf(service), 0);
    }

    setUp(() async {
      service = await insert('Grabado', isService: true);
      mug = await insert('Taza', units: 5);
    });

    test('create, edit, mount, dismount and delete', () async {
      await packs.createPack(pack());
      await check(2);
      final created = (await packs.getPacks()).single;
      expect(created.unitCost, 2);

      expect(await packs.adjustPackUnits(created.id!, assemble: true), isTrue);
      await check(1);
      expect(await packs.adjustPackUnits(created.id!, assemble: false), isTrue);
      await check(2);
      await packs.updatePack(created, pack(id: created.id, units: 1));
      await check(4);
      await packs.deletePack((await packs.getPacks()).single);
      await check(5);
    });

    test(
      'mounting still fails without mugs or with a deleted service',
      () async {
        await packs.createPack(pack(units: 5));
        final id = (await packs.getPacks()).single.id!;
        expect(await packs.adjustPackUnits(id, assemble: true), isFalse);
        await check(0);

        await products.addUnits(mug, 1);
        await products.deleteProduct(service);
        expect(await packs.adjustPackUnits(id, assemble: true), isFalse);
        await check(1);
      },
    );

    test(
      'a refunded pack opened as components restocks only the mug',
      () async {
        await packs.createPack(pack());
        final id = (await packs.getPacks()).single.id!;
        final sale = await sell(
          [],
          packItems: [
            SalePackItem(
              saleId: 0,
              packId: id,
              packName: 'p',
              quantity: 1,
              historicalPrice: 9,
            ),
          ],
        );
        await sales.processPartialRefund(
          originalSale: sale,
          itemsToRefund: const {},
          packsToRefund: {sale.packItems.single: 1},
          restockAsComponents: true,
          customRefundAmount: 9,
        );
        await check(3);
      },
    );
  });

  group('a service in packs that becomes a product', () {
    late int item;
    late Pack pack;
    Future<void> reload() async => pack = (await packs.getPacks()).single;
    Pack edited({int? units, int quantity = 1, double price = 9}) => Pack(
      id: pack.id,
      name: 'Pack',
      price: price,
      units: units ?? pack.units,
      items: [
        PackItem(productId: item, productName: 'Grabado', quantity: quantity),
      ],
    );
    Future<Sale> sellPack(int quantity) => sell(
      [],
      packItems: [
        SalePackItem(
          saleId: 0,
          packId: pack.id!,
          packName: 'p',
          quantity: quantity,
          historicalPrice: 9,
        ),
      ],
    );
    Future<void> refundPack(Sale sale, int q, {bool open = true}) =>
        sales.processPartialRefund(
          originalSale: sale,
          itemsToRefund: const {},
          packsToRefund: {sale.packItems.single: q},
          restockAsComponents: open,
          customRefundAmount: 9.0 * q,
        );
    Future<bool> mount(bool assemble) =>
        packs.adjustPackUnits(pack.id!, assemble: assemble);
    Future<void> convert() => products.updateProduct(
      ProductModel(id: item, name: 'Grabado', units: 5, price: 5, cost: 1),
    );

    setUp(() async {
      item = await insert('Grabado', isService: true);
      await packs.createPack(
        Pack(
          name: 'Pack',
          price: 9,
          units: 3,
          items: [
            PackItem(productId: item, productName: 'Grabado', quantity: 1),
          ],
        ),
      );
      await reload();
    });

    test('dismounting or deleting gives no stock', () async {
      await convert();
      await mount(false);
      expect(await unitsOf(item), 5);
      await packs.deletePack(pack);
      expect(await unitsOf(item), 5);
    });

    test('what is mounted afterwards does come back', () async {
      await convert();
      await mount(true);
      expect(await unitsOf(item), 4);
      await mount(false);
      expect(await unitsOf(item), 5);
      await mount(false);
      expect(await unitsOf(item), 5);
      await mount(true);
      await packs.deletePack(pack);
      expect(await unitsOf(item), 5);
    });

    test('mounting after selling out counts only the new ones', () async {
      await convert();
      await sellPack(3);
      await mount(true);
      expect(await unitsOf(item), 4);
      await mount(false);
      expect(await unitsOf(item), 5);
    });

    test('editing the pack only takes the units added', () async {
      await convert();
      await packs.updatePack(pack, edited(price: 12));
      expect(await unitsOf(item), 5);
      await packs.updatePack(pack, edited(units: 5));
      expect(await unitsOf(item), 3);
      await packs.updatePack(pack, edited(units: 3));
      expect(await unitsOf(item), 5);
      await packs.updatePack(pack, edited(units: 3, quantity: 2));
      expect(await unitsOf(item), 2);
      await packs.deletePack(pack);
      expect(await unitsOf(item), 5);
    });

    test('refunding a pack sold before gives no stock either', () async {
      final sale = await sellPack(2);
      await convert();
      await refundPack(sale, 1);
      expect(await unitsOf(item), 5);
      await refundPack((await sales.getSales()).single, 1, open: false);
      await mount(false);
      await mount(false);
      expect(await unitsOf(item), 5);
    });

    test('nor when the pack was deleted meanwhile', () async {
      final sale = await sellPack(2);
      await convert();
      await packs.deletePack(pack);
      await refundPack(sale, 2, open: false);
      expect(await unitsOf(item), 5);
    });
  });

  test('the history records the type only when it matters', () async {
    final id = await insert('Taza', units: 2);
    var log = await db.query('change_log', orderBy: 'id');
    expect(log.single['changed_fields'], isNot(contains('is_service')));

    await products.updateProduct(
      ProductModel(
        id: id,
        name: 'Taza',
        units: 2,
        price: 5,
        cost: 1,
        isService: true,
      ),
    );
    log = await db.query('change_log', orderBy: 'id');
    expect(log.last['changed_fields'], '["is_service"]');
  });
}
