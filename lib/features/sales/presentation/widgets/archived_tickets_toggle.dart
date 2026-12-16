import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';

/// Interruptor «Mostrar ocultos» junto al buscador del historial (SALES-023),
/// con el icono de una caja y el número de ocultos.
///
/// Animación: un ticket pequeño sale de la caja al mostrar los ocultos (o al
/// volver a mostrar uno) y entra en ella al esconderlos (o al ocultar uno);
/// la caja da un saltito al soltarlo o se aplasta al recibirlo.
class ArchivedTicketsToggle extends StatefulWidget {
  const ArchivedTicketsToggle({
    super.key,
    required this.count,
    required this.selected,
    required this.tooltip,
    required this.onPressed,
  });

  final int count;
  final bool selected;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<ArchivedTicketsToggle> createState() => _ArchivedTicketsToggleState();
}

class _ArchivedTicketsToggleState extends State<ArchivedTicketsToggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  /// true = el ticket entra en la caja; false = sale de ella.
  bool _goingIn = true;

  @override
  void didUpdateWidget(ArchivedTicketsToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      // Mostrar ocultos = sacarlos; esconderlos = meterlos
      _play(goingIn: !widget.selected);
    } else if (widget.count != oldWidget.count) {
      // Un ticket se oculta (entra) o se vuelve a mostrar (sale)
      _play(goingIn: widget.count > oldWidget.count);
    }
  }

  void _play({required bool goingIn}) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _goingIn = goingIn;
    _motion.forward(from: 0);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  double _clamp01(double v) => v.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = widget.selected;
    final boxColor = selected ? colors.onPrimaryContainer : colors.onSurface;

    final box = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Icon(
        selected ? Icons.archive : Icons.archive_outlined,
        key: ValueKey(selected),
        color: boxColor,
      ),
    );

    final icon = AnimatedBuilder(
      animation: _motion,
      builder: (context, _) {
        final t = _motion.value;
        final running = _motion.isAnimating;

        // Posición del ticket: -18 = por encima de la caja, 2 = dentro
        double ticketY = 0;
        double ticketOpacity = 0;
        double ticketAngle = 0;
        double boxLift = 0;
        double boxSquash = 1;

        if (running && _goingIn) {
          final p = Curves.easeIn.transform(_clamp01(t / 0.6));
          ticketY = lerpDouble(-18, 2, p)!;
          ticketAngle = (1 - p) * 0.35;
          ticketOpacity = t < 0.5 ? 1 : 1 - _clamp01((t - 0.5) / 0.12);
          if (t > 0.55) {
            boxSquash =
                1 - math.sin(_clamp01((t - 0.55) / 0.45) * math.pi) * 0.16;
          }
        } else if (running) {
          // La caja se abre con un saltito y el ticket sube y se desvanece
          boxLift = -math.sin(_clamp01(t / 0.3) * math.pi) * 3;
          final p = Curves.easeOutCubic.transform(_clamp01((t - 0.08) / 0.62));
          ticketY = lerpDouble(2, -18, p)!;
          ticketAngle = -p * 0.3;
          ticketOpacity = t < 0.08
              ? 0
              : t < 0.22
              ? (t - 0.08) / 0.14
              : 1 - _clamp01((t - 0.72) / 0.28);
        }

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(0, boxLift + (1 - boxSquash) * 12),
              child: Transform.scale(
                scaleX: 2 - boxSquash,
                scaleY: boxSquash,
                child: box,
              ),
            ),
            if (ticketOpacity > 0)
              Transform.translate(
                offset: Offset(0, ticketY),
                child: Transform.rotate(
                  angle: ticketAngle,
                  child: Opacity(
                    opacity: ticketOpacity,
                    child: Icon(
                      Icons.receipt_long,
                      size: 13,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );

    return BounceOnChange(
      trigger: widget.count,
      child: Badge(
        label: Text('${widget.count}'),
        backgroundColor: colors.secondary,
        textColor: colors.onSecondary,
        child: IconButton.outlined(
          isSelected: selected,
          tooltip: widget.tooltip,
          style: IconButton.styleFrom(
            minimumSize: const Size(52, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
            ),
            backgroundColor: selected
                ? colors.primaryContainer
                : Theme.of(context).cardColor,
          ),
          icon: icon,
          onPressed: widget.onPressed,
        ),
      ),
    );
  }
}
