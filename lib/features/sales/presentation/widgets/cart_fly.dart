import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';

/// Icono del carrito con sus unidades (SALES-019): destino de lo que vuela
/// desde el catálogo. Cada cambio de [trigger] es una llegada: bota y se
/// enciende un momento.
class CartCountIcon extends StatefulWidget {
  const CartCountIcon({
    super.key,
    required this.count,
    required this.label,
    required this.trigger,
    this.showCount = true,
  });

  final int count;

  /// "Artículos: 3", para TalkBack.
  final String label;
  final int trigger;

  /// false si la cantidad ya se lee al lado.
  final bool showCount;

  @override
  State<CartCountIcon> createState() => _CartCountIconState();
}

class _CartCountIconState extends State<CartCountIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arrival = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );

  @override
  void didUpdateWidget(CartCountIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger &&
        !MediaQuery.disableAnimationsOf(context)) {
      _arrival.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final empty = widget.count == 0;
    return Semantics(
      label: widget.label,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _arrival,
        builder: (context, _) {
          final t = _arrival.value;
          // Encendido al llegar y se apaga
          final glow = 1 - Curves.easeOut.transform(t);
          final tint = empty ? colors.onSurfaceVariant : colors.primary;
          return Transform.scale(
            scale: 1 + 0.22 * math.sin(math.pi * t) * (1 - t * 0.4),
            child: SizedBox(
              width: widget.showCount ? 52 : 42,
              height: 40,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 42,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        tint.withValues(alpha: 0.12),
                        colors.primary,
                        glow,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      size: 22,
                      color: Color.lerp(tint, colors.onPrimary, glow),
                    ),
                  ),
                  if (!empty && widget.showCount)
                    Positioned(
                      left: 28,
                      top: -6,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 24),
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).cardColor,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '${widget.count}',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1,
                            fontWeight: FontWeight.bold,
                            color: colors.onPrimary,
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

/// Una ficha con un «+» vuela en arco desde [from], el punto tocado, hasta
/// [to]. Solo visual: la unidad ya está en el carrito.
void flyToCart(
  OverlayState overlay, {
  required Offset from,
  required Offset to,
  required VoidCallback onArrive,
}) {
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInCubic,
          onEnd: () {
            entry.remove();
            onArrive();
          },
          builder: (context, t, _) {
            // Arco: sube un poco antes de caer en el carrito
            final x = from.dx + (to.dx - from.dx) * t;
            final y =
                from.dy + (to.dy - from.dy) * t - 90 * math.sin(math.pi * t);
            final size = 40 * (1 - 0.55 * t);
            return Stack(
              children: [
                Positioned(
                  left: x - size / 2,
                  top: y - size / 2,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add,
                      color: colors.onPrimary,
                      size: size * 0.6,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
  overlay.insert(entry);
}
