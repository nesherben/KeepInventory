import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';

/// Interruptor «Mostrar ocultos» junto al buscador del historial (SALES-023),
/// con el icono de una caja y el número de ocultos.
///
/// La caja está cerrada mientras los ocultos no se ven, y abierta con un
/// ticket asomando mientras se ven. Al ocultar o recuperar uno, la caja
/// cerrada se abre un momento para que entre o salga.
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
    with TickerProviderStateMixin {
  /// 0 = cerrada, 1 = abierta. Se puede invertir a medias sin saltos.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    reverseDuration: const Duration(milliseconds: 260),
    value: widget.selected ? 1 : 0,
  );

  /// Un ticket que entra o sale, sin cambiar si la caja queda abierta.
  late final AnimationController _visit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    value: 1,
  );
  bool _entering = true;

  @override
  void didUpdateWidget(ArchivedTicketsToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    final still = MediaQuery.disableAnimationsOf(context);
    if (widget.selected != oldWidget.selected) {
      if (still) {
        _open.value = widget.selected ? 1 : 0;
      } else {
        widget.selected ? _open.forward() : _open.reverse();
      }
    } else if (widget.count != oldWidget.count && !still) {
      _entering = widget.count > oldWidget.count;
      _visit.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _open.dispose();
    _visit.dispose();
    super.dispose();
  }

  /// Solapas y altura del ticket en este instante.
  ({double flaps, double ticket}) get _pose {
    final t = _open.value;
    // Primero se abren las solapas y después asoma el ticket
    var flaps = const Interval(0, 0.6, curve: Curves.easeOut).transform(t);
    var ticket = const Interval(0.3, 1, curve: Curves.easeOutBack).transform(t);
    if (_visit.isAnimating) {
      final v = _visit.value;
      final along = Curves.easeInOut.transform(_entering ? 1 - v : v);
      flaps = math.max(flaps, math.min(1, math.sin(v * math.pi) * 1.8));
      ticket = widget.selected
          // Abierta: el que asoma se hunde y vuelve a salir
          ? ticket * (1 - 0.7 * math.sin(v * math.pi))
          // Cerrada: entra del todo, o sale y las solapas se cierran
          : along * math.min(1, math.sin(v * math.pi) * 1.8);
    }
    return (flaps: flaps, ticket: ticket);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = widget.selected;

    return Badge(
      // Solo bota el número: el botón entero, no
      label: BounceOnChange(
        trigger: widget.count,
        child: Text('${widget.count}'),
      ),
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
        icon: AnimatedBuilder(
          animation: Listenable.merge([_open, _visit]),
          builder: (context, _) {
            final pose = _pose;
            return CustomPaint(
              size: const Size.square(24),
              painter: _TicketBoxPainter(
                flaps: pose.flaps,
                ticket: pose.ticket,
                color: selected ? colors.onPrimaryContainer : colors.onSurface,
                ticketColor: selected
                    ? colors.onPrimaryContainer
                    : colors.primary,
              ),
            );
          },
        ),
        onPressed: widget.onPressed,
      ),
    );
  }
}

/// Caja de cartón en una rejilla de 24. [flaps]: 0 cerrada, 1 abierta.
/// [ticket]: 0 dentro, 1 asomando.
class _TicketBoxPainter extends CustomPainter {
  _TicketBoxPainter({
    required this.flaps,
    required this.ticket,
    required this.color,
    required this.ticketColor,
  });

  final double flaps;
  final double ticket;
  final Color color;
  final Color ticketColor;

  static const _left = 4.0;
  static const _right = 20.0;
  static const _rim = 11.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    // Cerrada va centrada; al abrirse baja para dejar sitio al ticket
    canvas.translate(0, -3.5 * (1 - flaps));
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Ticket: solo se ve lo que sobresale del borde de la caja
    if (ticket > 0.01) {
      canvas.save();
      canvas.clipRect(const Rect.fromLTRB(0, -4, 24, _rim - 1));
      final top = _rim - 9.5 * ticket;
      final paper = Paint()
        ..color = ticketColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round;
      canvas.drawRect(Rect.fromLTRB(8.5, top, 15.5, top + 12), paper);
      canvas.drawLine(Offset(10.5, top + 3.2), Offset(13.5, top + 3.2), paper);
      canvas.drawLine(Offset(10.5, top + 6), Offset(13.5, top + 6), paper);
      canvas.restore();
    }

    // Cuerpo de la caja, con el asa
    canvas.drawPath(
      Path()
        ..moveTo(_left, _rim)
        ..lineTo(_left, 21)
        ..lineTo(_right, 21)
        ..lineTo(_right, _rim),
      stroke,
    );
    canvas.drawLine(const Offset(10, 15.5), const Offset(14, 15.5), stroke);

    // Solapas: cerradas se juntan en el centro; abiertas caen hacia fuera
    final angle = flaps * math.pi * 0.72;
    const length = (_right - _left) / 2;
    final reach = length - (length - 4.5) * flaps;
    final dx = math.cos(angle) * reach;
    final dy = math.sin(angle) * reach;
    canvas.drawLine(
      const Offset(_left, _rim),
      Offset(_left + dx, _rim - dy),
      stroke,
    );
    canvas.drawLine(
      const Offset(_right, _rim),
      Offset(_right - dx, _rim - dy),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_TicketBoxPainter old) =>
      old.flaps != flaps ||
      old.ticket != ticket ||
      old.color != color ||
      old.ticketColor != ticketColor;
}
