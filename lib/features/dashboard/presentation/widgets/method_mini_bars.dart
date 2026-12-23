import 'package:flutter/material.dart';

/// Barra fina partida en tramos, uno por forma de pago y en su color, con
/// su parte del total (tarjeta «Ventas de hoy», DASH-008). Sin cifras, así
/// que también se ve con el modo privacidad.
class MethodMiniBars extends StatelessWidget {
  const MethodMiniBars({super.key, required this.values, this.height = 3});

  /// Tramos (color, importe) en orden; los ≤ 0 no ocupan sitio.
  final List<(Color, double)> values;
  final double height;

  static const _minPart = 12;

  @override
  Widget build(BuildContext context) {
    final parts = values.where((e) => e.$2 > 0).toList();
    final total = parts.fold<double>(0, (t, e) => t + e.$2);
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    final animate = !MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: total <= 0
            ? ColoredBox(color: track)
            : TweenAnimationBuilder<double>(
                // Se rellena de izquierda a derecha al aparecer
                tween: Tween(begin: animate ? 0 : 1, end: 1),
                duration: animate
                    ? const Duration(milliseconds: 400)
                    : Duration.zero,
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => ColoredBox(
                  color: track,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: t,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < parts.length; i++) ...[
                            if (i > 0) const SizedBox(width: 2),
                            Expanded(
                              // Partes en milésimas para repartir el ancho;
                              // un tramo muy pequeño se sigue viendo
                              flex: (parts[i].$2 / total * 1000).round().clamp(
                                _minPart,
                                1000,
                              ),
                              child: ColoredBox(
                                color: parts[i].$1,
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
