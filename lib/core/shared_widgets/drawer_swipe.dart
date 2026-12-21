import 'package:flutter/material.dart';

import 'coach_marks.dart';

/// Abre el menú lateral deslizando a la derecha desde cualquier punto de la
/// pantalla (CORE-012). Va por encima del `Scaffold` de cada sección.
///
/// No lo abre si el dedo está moviendo otra cosa que se desliza hacia ese
/// lado: una fila de filtros, una tabla o pestañas que aún pueden volver
/// atrás (se detecta solo, por sus avisos de desplazamiento), o una zona
/// marcada con [NoDrawerSwipe]. Cuando esa cosa ya está al principio, el
/// gesto vuelve a abrir el menú.
class DrawerSwipe extends StatefulWidget {
  const DrawerSwipe({
    super.key,
    required this.scaffoldKey,
    required this.child,
    this.canOpen,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;
  final Widget child;

  /// Condición propia de la pantalla (por ejemplo, solo en la primera pestaña).
  final bool Function()? canOpen;

  /// Distancia horizontal que abre el menú y desvío vertical que lo impide.
  static const double openDistance = 50;
  static const double maxVerticalDrift = 30;

  @override
  State<DrawerSwipe> createState() => _DrawerSwipeState();
}

class _DrawerSwipeState extends State<DrawerSwipe> {
  /// Dedo que se sigue y dónde empezó; null = este gesto ya no abre el menú.
  int? _pointer;
  Offset? _start;

  /// Dedo que empezó en una zona [NoDrawerSwipe] activa.
  int? _blockedPointer;

  void _onDown(PointerDownEvent event) {
    if (_pointer != null) return; // solo el primer dedo
    _pointer = event.pointer;
    _start = event.pointer == _blockedPointer ? null : event.position;
  }

  void _onMove(PointerMoveEvent event) {
    final start = _start;
    if (event.pointer != _pointer || start == null) return;
    if (CoachMarks.isShowing) return;
    final moved = event.position - start;
    if (moved.dx > DrawerSwipe.openDistance &&
        moved.dy.abs() < DrawerSwipe.maxVerticalDrift) {
      _start = null;
      if (widget.canOpen?.call() ?? true) {
        widget.scaffoldKey.currentState?.openDrawer();
      }
    }
  }

  void _onEnd(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _start = null;
    _blockedPointer = null;
  }

  bool _onScroll(ScrollStartNotification notification) {
    final metrics = notification.metrics;
    // Arrastre del usuario en algo horizontal que aún puede ir hacia atrás:
    // el gesto es suyo, no del menú
    if (notification.dragDetails != null &&
        metrics.axis == Axis.horizontal &&
        metrics.pixels > metrics.minScrollExtent) {
      _start = null;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onEnd,
      onPointerCancel: _onEnd,
      child: NotificationListener<ScrollStartNotification>(
        onNotification: _onScroll,
        child: widget.child,
      ),
    );
  }
}

/// Zona con su propio deslizamiento horizontal (no un desplazamiento normal,
/// que [DrawerSwipe] ya detecta): mientras [active], un gesto que empiece en
/// ella no abre el menú.
class NoDrawerSwipe extends StatelessWidget {
  const NoDrawerSwipe({super.key, required this.child, this.active = true});

  final Widget child;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: active
          ? (event) =>
                context
                        .findAncestorStateOfType<_DrawerSwipeState>()
                        ?._blockedPointer =
                    event.pointer
          : null,
      child: child,
    );
  }
}
