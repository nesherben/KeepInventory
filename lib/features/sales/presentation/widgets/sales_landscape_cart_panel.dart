import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';

class SalesLandscapeCartPanel extends StatelessWidget {
  const SalesLandscapeCartPanel({
    super.key,
    required this.itemCountLabel,
    this.itemCountKey,
    this.itemCountBounce = 0,
    required this.totalSummary,
    required this.cartItems,
    required this.paymentMethodSelector,
    required this.checkoutButton,
  });

  final String itemCountLabel;

  /// Destino del vuelo al carrito y bote al llegar (SALES-019).
  final Key? itemCountKey;
  final int itemCountBounce;
  final Widget totalSummary;
  final Widget cartItems;
  final Widget paymentMethodSelector;
  final Widget checkoutButton;

  /// Por debajo de esta altura el pie del panel se compacta.
  static const double compactHeight = 420;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _build(context, compact: constraints.maxHeight < compactHeight),
    );
  }

  Widget _build(BuildContext context, {required bool compact}) {
    return Container(
      width: 380,
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BounceOnChange(
                  key: itemCountKey,
                  trigger: itemCountBounce,
                  child: Text(
                    itemCountLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                totalSummary,
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: cartItems),
          const Divider(height: 1),
          if (compact)
            // Móvil en horizontal: método de pago y COBRAR en una sola fila
            // para que las líneas del carrito sigan viéndose
            Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                8,
                12,
                8 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Row(
                children: [
                  Expanded(flex: 5, child: paymentMethodSelector),
                  const SizedBox(width: 8),
                  Expanded(flex: 4, child: checkoutButton),
                ],
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: paymentMethodSelector,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: SizedBox(width: double.infinity, child: checkoutButton),
            ),
          ],
        ],
      ),
    );
  }
}
