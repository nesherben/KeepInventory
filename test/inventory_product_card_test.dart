import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/inventory/presentation/widgets/inventory_product_widgets.dart';
import 'package:keepinventory/features/promotions/domain/combo_marks.dart';
import 'package:keepinventory/features/promotions/domain/promotion.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// INV-009: tarjeta de producto en móvil
void main() {
  late AppLocalizations l10n;
  late List<String> calls;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });
  setUp(() => calls = []);

  Product product(int id, String name, {double price = 8, int units = 5}) =>
      Product(id: id, name: name, units: units, price: price, cost: 3);
  final promo = Promotion(
    id: 1,
    name: '3 por 10 € en toda la papelería',
    type: 'bundle_fixed_price',
    threshold: 3,
    discountValue: 10,
  );

  Future<void> pump(
    WidgetTester tester,
    List<Widget> Function(InventoryProductActions) cards, {
    double width = 400,
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
    final actions = InventoryProductActions(
      onEditProduct: (_) => calls.add('editar'),
      onDeleteProduct: (_) => calls.add('borrar'),
      onEditImage: (_) => calls.add('foto'),
      onEditField: (_, f) => calls.add(f.name),
      onStockChange: (_, n) => calls.add('stock $n'),
      onEditPromotion: (_) => calls.add('promo'),
      onEditCategory: (_) => calls.add('categoria'),
    );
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
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: cards(actions),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('las etiquetas abren su selector y no alargan la tarjeta', (
    tester,
  ) async {
    await pump(
      tester,
      (a) => [
        InventoryProductCard(
          product: product(1, 'Gorra'),
          promotion: null,
          actions: a,
        ),
        InventoryProductCard(
          product: product(2, 'Taza'),
          promotion: promo,
          categoryName: 'Papelería',
          actions: a,
        ),
      ],
    );
    final cards = find.byType(InventoryProductCard);
    expect(
      tester.getSize(cards.first).height,
      tester.getSize(cards.last).height,
    );
    await tester.tap(find.text(promo.name));
    await tester.tap(find.text('Papelería'));
    expect(calls, ['promo', 'categoria']);
  });

  testWidgets('el stock queda en el mismo sitio en todas las tarjetas', (
    tester,
  ) async {
    await pump(
      tester,
      (a) => [
        InventoryProductCard(
          product: product(1, 'Gorra'),
          promotion: null,
          actions: a,
        ),
        InventoryProductCard(
          product: product(2, 'Pendientes', price: 1234.5, units: 120),
          promotion: null,
          packedUnits: 6,
          actions: a,
        ),
      ],
    );
    final steppers = find.byType(QuantityStepper);
    expect(
      tester.getTopRight(steppers.first).dx,
      tester.getTopRight(steppers.last).dx,
    );
    final first = find.byType(QuantityStepper).first;
    for (final icon in [Icons.add, Icons.remove]) {
      await tester.tap(find.descendant(of: first, matching: find.byIcon(icon)));
    }
    expect(calls, ['stock 1', 'stock -1']);
  });

  testWidgets('sin promoción ni categoría se ponen desde la tarjeta', (
    tester,
  ) async {
    await pump(
      tester,
      (a) => [
        InventoryProductCard(
          product: product(1, 'Gorra'),
          promotion: null,
          actions: a,
        ),
      ],
      width: 360,
    );
    await tester.tap(find.text(l10n.inventoryPromotionLabel));
    await tester.tap(find.text(l10n.productCategory));
    expect(calls, ['promo', 'categoria']);
    // Y no se repiten en el menú
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text(l10n.inventoryPromotionLabel), findsOneWidget);
    expect(find.text(l10n.productCategory), findsOneWidget);
  });

  testWidgets('todas miden lo mismo y respetan las tres columnas', (
    tester,
  ) async {
    await pump(
      tester,
      (a) => [
        InventoryProductCard(
          product: product(1, 'Gorra'),
          promotion: null,
          actions: a,
        ),
        InventoryProductCard(
          product: product(
            2,
            'Camiseta manga corta de algodón orgánico estampada a mano',
            units: 120,
          ),
          promotion: promo,
          categoryName: 'Accesorios y complementos de temporada',
          packedUnits: 3,
          combos: const [ComboMark(letter: 'A', name: 'Regalo')],
          actions: a,
        ),
      ],
    );
    final cards = find.byType(InventoryProductCard);
    expect(tester.getSize(cards.first), tester.getSize(cards.last));

    final photo = tester.getRect(find.byType(InventoryProductPhoto).last);
    expect(photo.width, photo.height);
    final combo = tester.getRect(find.byType(InventoryComboTag));
    expect(combo.top, greaterThanOrEqualTo(photo.bottom));
    expect(combo.center.dx, closeTo(photo.center.dx, 1));

    final stepper = tester.getRect(find.byType(QuantityStepper).last);
    // A la misma altura en todas, con o sin packs
    expect(
      stepper.center.dy - tester.getRect(cards.last).top,
      closeTo(
        tester.getCenter(find.byType(QuantityStepper).first).dy -
            tester.getRect(cards.first).top,
        1,
      ),
    );
    final name = tester.getRect(find.textContaining('Camiseta'));
    final category = tester.getRect(find.textContaining('Accesorios'));
    expect(name.left, greaterThan(photo.right));
    // El nombre pasa por encima del stock; los demás datos no
    expect(name.right, greaterThan(stepper.left));
    expect(category.right, lessThanOrEqualTo(stepper.left));
    expect(
      tester.getRect(find.byIcon(Icons.card_giftcard_outlined)).top,
      greaterThanOrEqualTo(stepper.bottom),
    );
  });

  testWidgets('en selección la tarjeta entera marca', (tester) async {
    await pump(
      tester,
      (a) => [
        InventoryProductCard(
          product: product(1, 'Gorra'),
          promotion: promo,
          actions: a,
          selectionMode: true,
          onSelectChanged: () => calls.add('marcar'),
        ),
      ],
    );
    await tester.tap(find.byIcon(Icons.add).first, warnIfMissed: false);
    expect(calls, ['marcar']);
  });

  for (final (width, scale) in [(320.0, 1.0), (360.0, 1.5), (320.0, 2.0)]) {
    testWidgets('sin desbordes a $width px con letra x$scale', (tester) async {
      await pump(
        tester,
        (a) => [
          for (final selecting in [false, true])
            InventoryProductCard(
              product: product(
                1,
                'Camiseta manga corta de algodón orgánico estampada a mano',
                price: 9999999.99,
                units: 99999,
              ),
              promotion: promo,
              categoryName: 'Accesorios y complementos de temporada',
              combos: const [
                ComboMark(letter: 'A', name: 'Regalo de papelería'),
                ComboMark(letter: 'AB', name: 'Vuelta al cole'),
              ],
              packedUnits: 120,
              actions: a,
              selectionMode: selecting,
            ),
        ],
        width: width,
        scale: scale,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
