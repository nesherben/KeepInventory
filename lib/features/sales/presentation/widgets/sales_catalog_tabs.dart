import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../inventory/domain/product.dart';
import '../../../packs/domain/pack.dart';
import '../../../promotions/domain/combo_marks.dart';
import '../../domain/sale_cart.dart';
import 'packs_grid_widget.dart';
import 'product_grid_widget.dart';

/// Lo que se puede hacer con un artículo del catálogo o del carrito.
class SaleItemActions<T> {
  const SaleItemActions({
    required this.add,
    required this.remove,
    required this.removeAll,
    required this.preview,
  });

  final void Function(T) add;
  final void Function(T) remove;
  final void Function(T) removeAll;
  final void Function(T) preview;
}

/// Catálogo de la caja: pestañas Productos y Packs, ya filtrados.
class SalesCatalogTabs extends StatelessWidget {
  const SalesCatalogTabs({
    super.key,
    required this.controller,
    required this.products,
    required this.packs,
    required this.catalogHasNoProducts,
    required this.catalogHasNoPacks,
    required this.cart,
    required this.comboMarks,
    required this.focusedProductId,
    required this.focusRequest,
    required this.firstItemKey,
    required this.productActions,
    required this.packActions,
    required this.crossAxisCount,
    required this.bottomPadding,
  });

  final TabController controller;
  final List<Product> products;
  final List<Pack> packs;

  /// No hay nada a la venta (y no solo que la búsqueda no encuentre nada).
  final bool catalogHasNoProducts;
  final bool catalogHasNoPacks;
  final SaleCart cart;

  /// Letra de los combos de cada producto, la misma que en Ofertas.
  final Map<int, List<ComboMark>> comboMarks;

  /// Producto resaltado, al llegar desde el aviso de combo a medias.
  final int? focusedProductId;
  final int focusRequest;

  /// Primer producto, para la guía de la caja.
  final GlobalKey firstItemKey;
  final SaleItemActions<Product> productActions;
  final SaleItemActions<Pack> packActions;
  final int crossAxisCount;

  /// Hueco para que el carrito plegado no tape la última fila.
  final double bottomPadding;

  /// Columnas del catálogo según el ancho disponible: tarjetas de ~150 dp (en
  /// una tablet caben muchas más que en un móvil), con un mínimo por diseño.
  static int columnsFor(double width, {required int min}) =>
      (width / 150).floor().clamp(min, 8);

  /// Pestaña sin nada que enseñar, por encima del carrito plegado.
  Widget _empty({required IconData icon, required String title}) => Padding(
    padding: EdgeInsets.only(bottom: bottomPadding),
    child: EmptyState(icon: icon, title: title),
  );

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      controller: controller,
      children: [
        products.isEmpty
            ? _empty(
                icon: Icons.inventory_2_outlined,
                title: catalogHasNoProducts
                    ? context.l10n.salesNoProducts
                    : context.l10n.salesNoProductsFound,
              )
            : ProductGridWidget(
                firstItemKey: firstItemKey,
                products: products,
                cart: cart.products,
                comboMarks: comboMarks,
                focusedProductId: focusedProductId,
                focusRequest: focusRequest,
                missingProductIds: {
                  for (final hint in cart.pricing.combos.hints)
                    for (final slot in hint.missing) ...slot.productIds,
                },
                bottomPadding: bottomPadding,
                crossAxisCount: crossAxisCount,
                onAddToCart: productActions.add,
                onRemoveFromCart: productActions.remove,
                onRemoveAllFromCart: productActions.removeAll,
                onShowPreview: productActions.preview,
              ),
        packs.isEmpty
            ? _empty(
                icon: Icons.card_giftcard_outlined,
                title: catalogHasNoPacks
                    ? context.l10n.packsEmpty
                    : context.l10n.noPacksFound,
              )
            : PacksGridWidget(
                packs: packs,
                cartPacks: cart.packs,
                bottomPadding: bottomPadding,
                crossAxisCount: crossAxisCount,
                onAddToCart: packActions.add,
                onRemoveFromCart: packActions.remove,
                onRemoveAllFromCart: packActions.removeAll,
                onShowPreview: packActions.preview,
              ),
      ],
    );
  }
}
