import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/services/feedback_service.dart';

import 'cart_fly.dart';

/// Carrito del móvil: hoja que se abre desde abajo tocando su cabecera o
/// arrastrándola (SALES-027).
class SalesCartSheet extends StatefulWidget {
  const SalesCartSheet({
    super.key,
    required this.controller,
    required this.minSize,
    required this.bodyHeight,
    required this.itemCountLabel,
    required this.itemCount,
    this.itemCountKey,
    required this.itemCountBounce,
    required this.hasExtraLine,
    required this.hasItems,
    required this.totalSummary,
    required this.cartItems,
    required this.paymentMethodSelector,
    required this.checkoutButton,
  });

  final DraggableScrollableController controller;
  final double minSize;
  final double bodyHeight;
  final String itemCountLabel;
  final int itemCount;

  /// Destino del vuelo al carrito y bote al llegar (SALES-019).
  final Key? itemCountKey;
  final ValueListenable<int> itemCountBounce;

  /// Hay una línea extra bajo el total (base tachada o ahorro): reserva hueco.
  final bool hasExtraLine;
  final bool hasItems;
  final Widget totalSummary;
  final Widget cartItems;
  final Widget paymentMethodSelector;
  final Widget checkoutButton;

  @override
  State<SalesCartSheet> createState() => _SalesCartSheetState();
}

class _SalesCartSheetState extends State<SalesCartSheet> {
  static const double _maxSize = 0.7;

  /// Recién abierto, COBRAR queda justo bajo el dedo que ha tocado la barra:
  /// un doble toque no puede registrar la venta.
  static const _guard = Duration(milliseconds: 600);
  Timer? _guardTimer;
  bool _justOpened = false;

  @override
  void dispose() {
    _guardTimer?.cancel();
    super.dispose();
  }

  void _guardCheckout() {
    _guardTimer?.cancel();
    setState(() => _justOpened = true);
    _guardTimer = Timer(_guard, () => setState(() => _justOpened = false));
  }

  /// Abre el carrito plegado o lo pliega si está abierto.
  void _toggle(BuildContext context) {
    final controller = widget.controller;
    if (!controller.isAttached) return;
    FeedbackService.tap();
    final opening = controller.size <= widget.minSize + 0.01;
    final target = opening ? _maxSize : widget.minSize;
    if (opening) _guardCheckout();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpTo(target);
      return;
    }
    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: widget.controller,
      initialChildSize: widget.minSize,
      minChildSize: widget.minSize,
      maxChildSize: _maxSize,
      // Al soltarlo acaba abierto o plegado, nunca a medias
      snap: true,
      builder: (context, scrollController) => LayoutBuilder(
        builder: (context, constraints) {
          final isExpanded =
              constraints.maxHeight > widget.minSize * widget.bodyHeight + 8;
          final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              // Sin sombra: un filo de 1px separa la hoja del catálogo
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: Stack(
                children: [
                  ListView(
                    controller: scrollController,
                    padding: EdgeInsets.only(
                      // Con línea extra bajo el total el encabezado es más alto
                      top: widget.hasExtraLine ? 89 : 75,
                      bottom: isExpanded && widget.hasItems
                          ? 170 + bottomInset
                          : 20,
                    ),
                    children: [if (isExpanded) widget.cartItems],
                  ),
                  // Antes que la cabecera: mientras la hoja se mueve, el total
                  // tapa el pie de cobro y no al revés
                  if (isExpanded && widget.hasItems)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          16,
                          16,
                          16 + bottomInset,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          border: Border(
                            top: BorderSide(
                              color: Theme.of(context).dividerColor,
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            widget.paymentMethodSelector,
                            const SizedBox(height: 12),
                            AbsorbPointer(
                              absorbing: _justOpened,
                              child: SizedBox(
                                width: double.infinity,
                                child: widget.checkoutButton,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    // Tocar la cabecera abre o pliega el carrito. Deja pasar el
                    // arrastre a la lista de debajo, que es la que mueve la hoja
                    child: Semantics(
                      button: true,
                      expanded: isExpanded,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => _toggle(context),
                        child: Stack(
                          children: [
                            IgnorePointer(
                              child: Container(
                                color: Theme.of(context).cardColor,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(height: 8),
                                    Container(
                                      width: 40,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outlineVariant,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          ValueListenableBuilder(
                                            key: widget.itemCountKey,
                                            valueListenable:
                                                widget.itemCountBounce,
                                            builder: (_, bounce, _) =>
                                                CartCountIcon(
                                                  count: widget.itemCount,
                                                  label: widget.itemCountLabel,
                                                  trigger: bounce,
                                                ),
                                          ),
                                          SizedBox(
                                            width: 40,
                                            height: widget.hasExtraLine
                                                ? 54
                                                : 40,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(height: 1),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 25,
                              left: 88,
                              right: 24,
                              child: Align(
                                alignment: Alignment.topRight,
                                child: widget.totalSummary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
