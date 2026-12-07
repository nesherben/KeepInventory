import 'package:flutter/material.dart';

/// Ojo dibujado del modo privacidad. Quieto en sus dos estados (abierto, o
/// cerrado con pestañas). Al activar la privacidad el párpado baja rápido y
/// se cierra; al desactivarla se abre, da un parpadeo rápido y queda abierto. El color pasa al nuevo a lo largo del gesto. Sin animaciones del
/// sistema cambia al momento.
class BlinkingEyeIcon extends StatefulWidget {
  const BlinkingEyeIcon({
    super.key,
    required this.closed,
    this.color,
    this.size,
  });

  final bool closed;
  final Color? color;
  final double? size;

  @override
  State<BlinkingEyeIcon> createState() => _BlinkingEyeIconState();
}

class _BlinkingEyeIconState extends State<BlinkingEyeIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _gesture = AnimationController(vsync: this);

  // Párpado a lo largo del gesto (0 cerrado, 1 abierto)
  late Animation<double> _open = AlwaysStoppedAnimation(widget.closed ? 0 : 1);

  // Color de partida del gesto (se funde al nuevo según avanza)
  Color? _fromColor;
  Color? _lastColor;

  @override
  void didUpdateWidget(BlinkingEyeIcon old) {
    super.didUpdateWidget(old);
    if (old.closed == widget.closed) return;
    final open = _open.value;
    _fromColor = _lastColor;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _open = AlwaysStoppedAnimation(widget.closed ? 0 : 1);
      _fromColor = null;
      _gesture.value = 1;
      return;
    }
    if (widget.closed) {
      // El párpado baja rápido y se cierra (ocultar es urgente)
      _gesture.duration = const Duration(milliseconds: 220);
      _open = Tween<double>(
        begin: open,
        end: 0,
      ).chain(CurveTween(curve: Curves.easeInCubic)).animate(_gesture);
    } else {
      // Se abre, parpadeo rápido y queda abierto
      _gesture.duration = const Duration(milliseconds: 520);
      _open = TweenSequence<double>([
        _step(open, 1, 34, Curves.easeOutCubic),
        _step(1, 0.05, 18, Curves.easeInCubic),
        _step(0.05, 1, 48, Curves.easeOutBack),
      ]).animate(_gesture);
    }
    _gesture.forward(from: 0);
  }

  static TweenSequenceItem<double> _step(
    double from,
    double to,
    double weight,
    Curve curve,
  ) => TweenSequenceItem(
    tween: Tween(begin: from, end: to).chain(CurveTween(curve: curve)),
    weight: weight,
  );

  Color _colorFor(Color target) {
    var color = target;
    final from = _fromColor;
    if (from != null && from != target) {
      final t = _gesture.value;
      color = Color.lerp(from, target, t)!;
      if (t >= 1) _fromColor = null;
    }
    return _lastColor = color;
  }

  @override
  void dispose() {
    _gesture.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final size = widget.size ?? iconTheme.size ?? 24;
    final target = widget.color ?? iconTheme.color ?? Colors.black;
    return SizedBox.square(
      dimension: size,
      child: AnimatedBuilder(
        animation: _gesture,
        builder: (context, _) => CustomPaint(
          painter: _EyePainter(open: _open.value, color: _colorFor(target)),
        ),
      ),
    );
  }
}

class _EyePainter extends CustomPainter {
  _EyePainter({required this.open, required this.color});

  final double open;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Dibujado en una rejilla de 24 como los iconos de Material
    canvas.scale(size.width / 24, size.height / 24);
    final t = open.clamp(0.0, 1.15);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Párpados: cerrado, los dos coinciden en un arco hacia abajo
    final upper = 15.5 - 12.5 * t;
    final lower = 15.5 + 4.5 * t;
    final eye = Path()
      ..moveTo(2, 12)
      ..cubicTo(6, upper, 18, upper, 22, 12)
      ..cubicTo(18, lower, 6, lower, 2, 12)
      ..close();

    // Pupila recortada por los párpados (se esconde al cerrar)
    if (t > 0.02) {
      canvas.save();
      canvas.clipPath(eye);
      canvas.drawCircle(const Offset(12, 12), 3.6, Paint()..color = color);
      canvas.restore();
    }
    canvas.drawPath(eye, stroke);

    // Pestañas al cerrarse del todo
    final lashes = (1 - t / 0.3).clamp(0.0, 1.0);
    if (lashes > 0) {
      final lash = Paint()
        ..color = color.withValues(alpha: color.a * lashes)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      // Puntos sobre el arco cerrado (y = 12 + 2.6 en el centro)
      for (final (x, y, dx, dy) in const [
        (6.5, 13.7, -1.4, 2.2),
        (12.0, 14.6, 0.0, 2.6),
        (17.5, 13.7, 1.4, 2.2),
      ]) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + dx * lashes, y + dy * lashes),
          lash,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_EyePainter old) => old.open != open || old.color != color;
}
