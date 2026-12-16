import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/inventory/presentation/widgets/inventory_products_table.dart';
import 'package:keepinventory/features/promotions/domain/combo_marks.dart';
import 'package:keepinventory/features/promotions/domain/promotion.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('table forwards product edit actions', (tester) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    final product = Product(id: 1, name: 'Taza', units: 4, price: 5, cost: 2);
    Product? editedProduct;
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: InventoryProductsTable(
              products: [product],
              promotions: const {},
              onEditProduct: (value) => editedProduct = value,
              onDeleteProduct: (_) {},
              onEditImage: (_) {},
              onEditField: (_, _) {},
              onStockChange: (_, _) {},
              onEditPromotion: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text(localizations.tableName), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(localizations.editAll));
    await tester.pumpAndSettle();

    expect(editedProduct, product);
  });

  // INV-009: el ancho que sobra es para el nombre
  group('anchos', () {
    // La fuente de pruebas es mucho más ancha: se mide con la de Android
    setUpAll(() async {
      final root = Platform.environment['FLUTTER_ROOT'];
      final loader = FontLoader('Roboto');
      for (final name in ['Regular', 'Medium', 'Bold']) {
        final bytes = File(
          '$root/bin/cache/artifacts/material_fonts/Roboto-$name.ttf',
        ).readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    });

    late AppLocalizations l10n;
    final edited = <String>[];
    const longName =
        'Camiseta manga corta de algodón orgánico estampada a mano';

    Future<void> pump(
      WidgetTester tester,
      double width, {
      double scale = 1,
      bool selecting = false,
      Promotion? promotion,
      double price = 18,
      double cost = 7,
      int units = 24,
      int packed = 6,
      List<ComboMark>? combos,
    }) async {
      l10n = await AppLocalizations.delegate.load(const Locale('es'));
      edited.clear();
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: InventoryProductsTable(
                minWidth: width,
                selectionMode: selecting,
                products: [
                  Product(
                    id: 1,
                    name: longName,
                    units: units,
                    price: price,
                    cost: cost,
                    promotionId: promotion?.id,
                  ),
                  Product(id: 2, name: 'Gorra', units: 0, price: 8, cost: 3),
                ],
                promotions: {1: ?promotion},
                categoryNames: const {},
                packedUnits: {1: packed},
                combos: {1: ?combos},
                onSort: (_) {},
                onEditProduct: (_) {},
                onDeleteProduct: (_) {},
                onEditImage: (_) {},
                onEditField: (_, _) {},
                onStockChange: (_, _) {},
                onEditPromotion: (_) => edited.add('promo'),
                onEditCategory: (_) => edited.add('categoria'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final selecting in [false, true]) {
      testWidgets('cabe a 800 px (selección: $selecting)', (tester) async {
        await pump(tester, 800, selecting: selecting);
        expect(
          tester.getSize(find.byType(InventoryProductsTable)).width,
          lessThanOrEqualTo(800),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('con cifras grandes, promoción y combo el menú ⋮ sigue a la '
        'vista a 800 px', (tester) async {
      await pump(
        tester,
        800,
        price: 12345.67,
        cost: 2000,
        units: 1250,
        packed: 258,
        promotion: Promotion(
          id: 1,
          name: 'Lleva 3 camisetas y paga solo 2 en la feria',
          type: 'bundle_fixed_price',
          threshold: 3,
          discountValue: 2,
        ),
        combos: const [ComboMark(letter: 'A', name: 'Camiseta con taza')],
      );
      expect(
        tester.getRect(find.byIcon(Icons.more_vert).first).right,
        lessThanOrEqualTo(800),
      );
      expect(find.text('A'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('con sitio el nombre no se corta y se alinea con su cabecera', (
      tester,
    ) async {
      await pump(tester, 1400);
      expect(tester.getSize(find.byType(InventoryProductsTable)).width, 1400);
      final name = tester.getRect(find.text(longName));
      expect(name.height, lessThan(30)); // una sola línea
      expect(
        name.left,
        closeTo(
          tester.getTopLeft(find.text(l10n.tableName.toUpperCase())).dx,
          1,
        ),
      );
    });

    testWidgets(
      'promoción vacía como «Sin promoción» y categoría bajo el nombre',
      (tester) async {
        await pump(tester, 1200);
        expect(find.text(l10n.noPromotion), findsWidgets);
        await tester.tap(find.text(l10n.noPromotion).first);
        await tester.tap(find.text(l10n.productCategory).first);
        expect(edited, ['promo', 'categoria']);
      },
    );

    testWidgets('letra grande sin desbordes', (tester) async {
      await pump(tester, 900, scale: 2);
      expect(tester.takeException(), isNull);
    });
  });
}
