import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../domain/sale_cart.dart';
import 'sales_cart_sheet.dart';
import 'sales_landscape_cart_panel.dart';

/// Reparte la caja: en vertical, el catálogo con el carrito desplegable
/// encima; en horizontal y tablet, el carrito fijo al lado.
class SalesBody extends StatelessWidget {
  const SalesBody({
    super.key,
    required this.cart,
    required this.header,
    required this.catalog,
    required this.totalSummary,
    required this.cartItems,
    required this.paymentMethodSelector,
    required this.checkoutButton,
    required this.cartSheetController,
    required this.onCartMinSize,
    required this.itemCountKey,
    required this.itemCountBounce,
  });

  final SaleCart cart;

  /// Buscador y categorías.
  final Widget header;
  final Widget Function({
    required double width,
    required int minColumns,
    required double bottomPadding,
  })
  catalog;
  final Widget totalSummary;
  final Widget cartItems;
  final Widget paymentMethodSelector;
  final Widget Function({required bool large, bool compact}) checkoutButton;
  final DraggableScrollableController cartSheetController;

  /// Altura del carrito plegado (fracción), para poder recogerlo.
  final ValueChanged<double> onCartMinSize;
  final GlobalKey itemCountKey;
  final ValueNotifier<int> itemCountBounce;

  /// Cabecera del carrito plegado: asa, artículos y total. Se le suma la barra
  /// de navegación de Android, para que no la tape.
  static const double _foldedHeight = 96;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return screen.width > screen.height
        ? _landscape(context, screen)
        : _portrait(screen);
  }

  Widget _landscape(BuildContext context, Size screen) => Row(
    children: [
      Expanded(
        flex: 3,
        child: Column(
          children: [
            header,
            // El ancho real: cambia al plegar el menú lateral
            Expanded(
              child: LayoutBuilder(
                builder: (context, space) => catalog(
                  width: space.maxWidth,
                  minColumns: 4,
                  bottomPadding: 16,
                ),
              ),
            ),
          ],
        ),
      ),
      const VerticalDivider(width: 1, thickness: 1),
      SalesLandscapeCartPanel(
        itemCountLabel: context.l10n.cartItemsCount(cart.itemCount.toString()),
        itemCount: cart.itemCount,
        itemCountKey: itemCountKey,
        itemCountBounce: itemCountBounce,
        totalSummary: totalSummary,
        cartItems: cartItems,
        paymentMethodSelector: paymentMethodSelector,
        checkoutButton: checkoutButton(
          large: false,
          compact: screen.height < SalesLandscapeCartPanel.compactHeight + 160,
        ),
      ),
    ],
  );

  Widget _portrait(Size screen) => LayoutBuilder(
    builder: (context, bodyConstraints) {
      final navBar = MediaQuery.viewPaddingOf(context).bottom;
      final minSize = ((_foldedHeight + navBar) / bodyConstraints.maxHeight)
          .clamp(0.08, 0.3);
      onCartMinSize(minSize);
      return Stack(
        children: [
          Column(
            children: [
              header,
              Expanded(
                child: catalog(
                  width: screen.width,
                  minColumns: 3,
                  // Que el carrito plegado no tape la última fila
                  bottomPadding: minSize * bodyConstraints.maxHeight + 24,
                ),
              ),
            ],
          ),
          SalesCartSheet(
            controller: cartSheetController,
            minSize: minSize,
            bodyHeight: bodyConstraints.maxHeight,
            itemCountLabel: context.l10n.cartItemsCount(
              cart.itemCount.toString(),
            ),
            itemCount: cart.itemCount,
            itemCountKey: itemCountKey,
            itemCountBounce: itemCountBounce,
            hasExtraLine: cart.hasAdjustment || cart.lineDiscounts.isNotEmpty,
            hasItems: cart.isNotEmpty,
            totalSummary: totalSummary,
            cartItems: cartItems,
            paymentMethodSelector: paymentMethodSelector,
            checkoutButton: checkoutButton(large: true),
          ),
        ],
      );
    },
  );
}
