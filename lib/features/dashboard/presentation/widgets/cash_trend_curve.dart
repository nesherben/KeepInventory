import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Curva del acumulado de la tarjeta de caja (DASH-015): cómo ha crecido la
/// caja en las últimas fechas con ventas. Línea suave blanca con relleno
/// degradado y un punto en la última fecha; sin ejes ni cifras (también se
/// ve con el modo privacidad). Se dibuja de izquierda a derecha al aparecer.
class CashTrendCurve extends StatelessWidget {
  const CashTrendCurve({
    super.key,
    required this.values,
    this.width = 112,
    this.height = 40,
  });

  /// Acumulado en cada punto, de más antiguo a más reciente (≥ 2 puntos).
  final List<double> values;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      // La clave hace que se vuelva a dibujar cuando cambian los datos
      key: ValueKey(Object.hashAll(values)),
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: animate ? const Duration(milliseconds: 700) : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => CustomPaint(
        size: Size(width, height),
        painter: _CurvePainter(values, t),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.values, this.progress);

  final List<double> values;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    // Margen para el grosor de la línea y el punto final, igual arriba y
    // abajo: la curva queda centrada en su hueco
    const pad = 7.0;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;
    final pts = [
      for (var i = 0; i < values.length; i++)
        Offset(
          pad + w * i / (values.length - 1),
          // Sin variación: línea a media altura
          pad + (span <= 0 ? h / 2 : h * (1 - (values[i] - lo) / span)),
        ),
    ];

    // Curva suave (Catmull-Rom → Bézier), sin pasarse de los puntos
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[math.max(i - 1, 0)];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[math.min(i + 2, pts.length - 1)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      line.cubicTo(
        c1.dx,
        c1.dy.clamp(math.min(p1.dy, p2.dy), math.max(p1.dy, p2.dy)),
        c2.dx,
        c2.dy.clamp(math.min(p1.dy, p2.dy), math.max(p1.dy, p2.dy)),
        p2.dx,
        p2.dy,
      );
    }

    // Se descubre de izquierda a derecha al aparecer
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));

    final fill = Path.from(line)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.32),
            Colors.white.withValues(alpha: 0.06),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    // Punto de la última fecha, al terminar de dibujarse
    if (progress > 0.95) {
      final o = (progress - 0.95) / 0.05;
      canvas.drawCircle(
        pts.last,
        6,
        Paint()..color = Colors.white.withValues(alpha: 0.3 * o),
      );
      canvas.drawCircle(
        pts.last,
        3.5,
        Paint()..color = Colors.white.withValues(alpha: o),
      );
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.progress != progress || old.values != values;
}
