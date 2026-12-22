import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Papelera dibujada con la tapa aparte, para que se abra sin que gire o se
/// deforme el cubo. [open]: 0 = cerrada, 1 = tapa levantada (se puede pasar
/// un poco, para los rebotes). Quieta es igual que `Icons.delete_outline`.
class TrashIcon extends StatelessWidget {
  const TrashIcon({super.key, this.open = 0, this.color, this.size});

  final double open;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    // Centrada: un diálogo impone su ancho al icono y la deformaría
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: CustomPaint(
        size: Size.square(size ?? theme.size ?? 24),
        painter: _TrashPainter(
          open: open,
          color: color ?? theme.color ?? Colors.black,
        ),
      ),
    );
  }
}

class _TrashPainter extends CustomPainter {
  _TrashPainter({required this.open, required this.color});

  final double open;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Rejilla de 24, como los iconos de Material
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      Path()
        ..moveTo(7, 8)
        ..lineTo(7, 20)
        ..lineTo(17, 20)
        ..lineTo(17, 8)
        ..close(),
      stroke,
    );

    // La tapa gira sobre su esquina derecha y sube un poco
    canvas.save();
    canvas.translate(19, 6 - 1.2 * open);
    canvas.rotate(0.42 * open);
    canvas.translate(-19, -6);
    final fill = Paint()..color = color;
    canvas.drawRect(const Rect.fromLTRB(5, 4, 19, 6), fill);
    canvas.drawRect(const Rect.fromLTRB(9, 3, 15, 4.5), fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrashPainter old) =>
      old.open != open || old.color != color;
}

/// Tapa que se abre y cae con dos rebotes cada vez más cortos ([t] de 0 a 1).
double trashLidBounce(double t) {
  if (t <= 0 || t >= 1) return 0;
  return math.sin(t * math.pi * 3).abs() * (1 - t) * (1 - t) * 1.5;
}
