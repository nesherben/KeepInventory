import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/core/shared_widgets/service_tag.dart';
import 'package:keepinventory/features/inventory/data/product_model.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/inventory/presentation/widgets/inventory_product_widgets.dart';
import 'package:keepinventory/features/inventory/presentation/widgets/product_form_dialog.dart';
import 'package:keepinventory/features/promotions/domain/combo.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/features/sales/domain/sale_cart_pricing_calculator.dart';
import 'package:keepinventory/features/sales/presentation/widgets/cart_items_list_widget.dart';
import 'package:keepinventory/features/sales/presentation/widgets/catalog_tile.dart';
import 'package:keepinventory/features/sales/presentation/widgets/partial_refund_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// INV-016 y SALES-030 en pantalla
void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 1100);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('form', () {
    late List<ProductModel> saved;
    setUp(() => saved = []);
    Future<void> open(
      WidgetTester tester, {
      Product? product,
      int packed = 0,
    }) => pump(
      tester,
      ProductFormDialog(
        productToEdit: product,
        promotionsMap: const {},
        packedUnits: packed,
        onSave: (p, _) async => saved.add(p),
      ),
    );
    Finder field(String label) => find.widgetWithText(TextFormField, label);
    Future<void> choose(WidgetTester tester, String type) async {
      await tester.tap(find.text(type));
      await tester.pumpAndSettle();
    }

    testWidgets('a new service needs no units', (tester) async {
      await open(tester);
      expect(field(l10n.unitsInStock), findsOneWidget);
      await choose(tester, 'Servicio');
      expect(field(l10n.unitsInStock), findsNothing);
      expect(find.text(l10n.itemServiceHint), findsOneWidget);
      expect(find.text(l10n.serviceFormNewTitle), findsOneWidget);

      await tester.enterText(field(l10n.serviceName), 'Grabado');
      await tester.enterText(field(l10n.salePrice), '5');
      await tester.enterText(field(l10n.acquisitionCost), '1');
      await tester.tap(find.text(l10n.saveAndAddAnother));
      await tester.pumpAndSettle();
      expect((saved.single.isService, saved.single.units), (true, 0));
      // El siguiente vuelve a empezar como producto
      expect(field(l10n.unitsInStock), findsOneWidget);
    });

    testWidgets('typed units survive switching back and forth', (tester) async {
      await open(tester);
      await tester.enterText(field(l10n.unitsInStock), '12');
      await choose(tester, 'Servicio');
      await choose(tester, 'Producto');
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('turning a product into a service warns about its units', (
      tester,
    ) async {
      await open(
        tester,
        product: Product(id: 1, name: 'Taza', units: 7, price: 5, cost: 1),
      );
      expect(find.text(l10n.itemServiceUnitsLost(7)), findsNothing);
      await choose(tester, 'Servicio');
      expect(find.text(l10n.itemServiceUnitsLost(7)), findsOneWidget);
      await tester.tap(find.text(l10n.update));
      await tester.pumpAndSettle();
      expect((saved.single.isService, saved.single.units), (true, 0));
    });

    testWidgets('turning a service into a product asks for units', (
      tester,
    ) async {
      await open(
        tester,
        product: Product(
          id: 1,
          name: 'Grabado',
          units: 0,
          price: 5,
          cost: 1,
          isService: true,
        ),
        packed: 3,
      );
      expect(find.text(l10n.itemServiceToProductPacks(3)), findsNothing);
      await choose(tester, 'Producto');
      expect(find.text(l10n.itemServiceToProductPacks(3)), findsOneWidget);
      await tester.tap(find.text(l10n.update));
      await tester.pumpAndSettle();
      expect(saved, isEmpty);
      expect(find.text(l10n.required), findsOneWidget);
    });
  });

  testWidgets('inventory shows the tag instead of the counter', (tester) async {
    await pump(
      tester,
      InventoryStockStepper(
        product: Product(
          id: 1,
          name: 'Grabado',
          units: 0,
          price: 5,
          cost: 1,
          isService: true,
        ),
        actions: InventoryProductActions(
          onEditProduct: (_) {},
          onDeleteProduct: (_) {},
          onEditImage: (_) {},
          onEditField: (_, _) {},
          onStockChange: (_, _) {},
          onEditPromotion: (_) {},
        ),
      ),
    );
    expect(find.text('Servicio'), findsOneWidget);
    expect(find.byType(QuantityStepper), findsNothing);
  });

  testWidgets('a service tile is not greyed out', (tester) async {
    await pump(
      tester,
      SizedBox(
        width: 110,
        height: 160,
        child: CatalogTile(
          image: const SizedBox(),
          name: 'Grabado',
          price: 5,
          stock: null,
          quantityInCart: 0,
          onTap: () {},
          onLongPress: () {},
          onRemove: () {},
          onRemoveAll: () {},
        ),
      ),
    );
    expect(find.byIcon(serviceIcon), findsOneWidget);
    expect(find.byType(ColorFiltered), findsNothing);
  });

  testWidgets('the refund marks what was sold as a service', (tester) async {
    await pump(
      tester,
      PartialRefundDialog(
        sale: Sale(
          id: 1,
          date: DateTime(2026, 12, 1),
          totalAmount: 13,
          items: [
            SaleItem(
              productId: 1,
              productName: 'Grabado',
              quantity: 1,
              historicalPrice: 5,
              originalPrice: 5,
              isService: true,
            ),
            SaleItem(
              productId: 2,
              productName: 'Taza',
              quantity: 1,
              historicalPrice: 8,
              originalPrice: 8,
            ),
          ],
        ),
        onConfirm: ({
          required itemsToRefund,
          required packsToRefund,
          required restockAsComponents,
          required customRefundAmount,
        }) async {},
      ),
    );
    expect(find.byType(ServiceTag), findsOneWidget);
  });

  testWidgets('a combo hint can be completed with a service', (tester) async {
    final mug = Product(id: 1, name: 'Taza', units: 9, price: 8, cost: 3);
    final service = Product(
      id: 2,
      name: 'Grabado',
      units: 0,
      price: 5,
      cost: 1,
      isService: true,
    );
    final cart = {mug: 1};
    final added = <Product>[];
    await pump(
      tester,
      CartItemsListWidget(
        cart: cart,
        cartPacks: const {},
        promotionsMap: const {},
        pricing: SaleCartPricingCalculator.price(
          products: cart,
          packs: const {},
          promotions: const {},
          combos: [
            Combo(
              id: 1,
              name: 'Taza grabada',
              price: 10,
              slots: [
                ComboSlot(name: 'Taza', productIds: const [1]),
                ComboSlot(name: 'Grabado', productIds: const [2]),
              ],
            ),
          ],
        ),
        catalog: [mug, service],
        onAddToCart: added.add,
        onRemoveFromCart: (_) {},
        onRemoveAllFromCart: (_) {},
        onRemovePackFromCart: (_) {},
        onRemoveAllPackFromCart: (_) {},
      ),
    );
    await tester.tap(find.text(l10n.comboAddMissing));
    expect(added, [service]);
  });
}
