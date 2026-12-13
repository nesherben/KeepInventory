import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/promotions/domain/combo_marks.dart';
import 'package:keepinventory/features/promotions/domain/promotion.dart';
import 'package:keepinventory/features/sales/domain/sale_cart_pricing_calculator.dart';
import 'package:keepinventory/features/sales/presentation/widgets/item_preview_info.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// SALES-021: vista previa de un artículo de la caja
void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  final product = Product(
    id: 1,
    name: 'Taza de cerámica esmaltada hecha a mano con asa grande',
    units: 4,
    price: 5,
    cost: 2,
    promotionId: 1,
  );
  final promotions = {
    1: Promotion(
      id: 1,
      name: '3 por 12 €',
      type: 'bundle_fixed_price',
      threshold: 3,
      discountValue: 12,
    ),
  };

  /// Vista previa sobre un carrito de verdad.
  Future<Map<Product, int>> open(
    WidgetTester tester, {
    Size size = const Size(411, 890),
    double scale = 1,
    int stock = 4,
    Widget? image,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final cart = <Product, int>{};
    ItemPreviewData read() {
      final pricing = SaleCartPricingCalculator.price(
        products: cart,
        packs: const {},
        promotions: promotions,
      );
      return ItemPreviewData(
        title: product.name,
        price: product.price,
        stock: stock,
        quantity: cart[product] ?? 0,
        total: pricing.totalOf(product),
        promoName: '3 por 12 €',
        promoMissing: SaleCartPricingCalculator.missingForPromotion(
          product,
          pricing.loose,
          promotions,
        ),
        combos: const [ComboMark(letter: 'A', name: 'Desayuno')],
      );
    }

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
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showItemPreview(
                context,
                icon: Icons.inventory_2_outlined,
                image: image,
                read: read,
                onAdd: () {
                  final n = cart[product] ?? 0;
                  if (n < stock) cart[product] = n + 1;
                },
                onRemove: () {
                  final n = cart[product]! - 1;
                  n == 0 ? cart.remove(product) : cart[product] = n;
                },
                onRemoveAll: () => cart.remove(product),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return cart;
  }

  Future<void> add(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
  }

  testWidgets('suma y resta con el total real de la promoción', (tester) async {
    final cart = await open(tester);
    expect(find.text('Combo A · Desayuno'), findsOneWidget);
    expect(find.text(l10n.salesPreviewPromoMissing(3)), findsOneWidget);

    await tester.tap(find.text(l10n.addToCart));
    await tester.pumpAndSettle();
    expect(find.text(l10n.salesPreviewPromoMissing(2)), findsOneWidget);
    expect(find.text(l10n.unitsRemaining(3)), findsOneWidget);

    await add(tester);
    await add(tester);
    expect(cart[product], 3);
    expect(find.text(l10n.offerApplied), findsOneWidget);
    // 12 € en vez de 15 €, que sale tachado
    expect(find.text('12,00 €'), findsOneWidget);
    expect(find.text('15,00 €'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();
    expect(find.text('10,00 €'), findsOneWidget);
    expect(find.text(l10n.salesPreviewPromoMissing(1)), findsOneWidget);
  });

  testWidgets('quitar todas vuelve a Añadir sin mover el panel', (
    tester,
  ) async {
    final cart = await open(tester);
    final top = tester.getTopLeft(find.byType(ItemPreview)).dy;
    await tester.tap(find.text(l10n.addToCart));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(ItemPreview)).dy, top);
    await add(tester);
    // Con varias, mantener pulsado − las quita todas
    await tester.longPress(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();
    expect(cart, isEmpty);
    // Con una, − pasa a papelera
    await tester.tap(find.text(l10n.addToCart));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(cart, isEmpty);
    expect(find.text(l10n.addToCart), findsOneWidget);
  });

  testWidgets('sin stock no se puede añadir', (tester) async {
    final cart = await open(tester, stock: 0);
    await tester.tap(find.text(l10n.outOfStock).last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(cart, isEmpty);
  });

  testWidgets('el panel se cierra tirando hacia abajo', (tester) async {
    await open(tester);
    await tester.fling(
      find.text('Combo A · Desayuno'),
      const Offset(0, 300),
      1200,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ItemPreview), findsNothing);
  });

  testWidgets('la foto ocupa todo el ancho y se abre entera', (tester) async {
    await open(tester, image: const ColoredBox(color: Colors.teal));
    final photo = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == Colors.teal,
    );
    expect(tester.getSize(photo), const Size(411, 411));
    await tester.tap(photo);
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byType(InteractiveViewer));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.byType(ItemPreview), findsOneWidget);
  });

  for (final size in const [Size(360, 640), Size(800, 1200), Size(1280, 800)]) {
    testWidgets('cabe a ${size.width} con letra al 130 % y foto', (
      tester,
    ) async {
      await open(
        tester,
        size: size,
        scale: 1.3,
        image: const ColoredBox(color: Colors.teal),
      );
      await tester.tap(find.text(l10n.addToCart));
      await tester.pumpAndSettle();
      await add(tester);
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.add).hitTestable(), findsOneWidget);
    });
  }
}
