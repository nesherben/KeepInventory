import 'package:flutter/material.dart';

import 'app_side_rail.dart';
import 'coach_marks.dart';

/// Pantalla sencilla de la app: título, menú lateral y contenido.
class MainScaffold extends StatefulWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const MainScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// Dónde empezó el dedo, para abrir el menú deslizando a la derecha desde
  /// cualquier punto, como en las demás pantallas (CORE-012).
  Offset? _start;

  void _onMove(PointerMoveEvent event) {
    final start = _start;
    if (start == null || CoachMarks.isShowing) return;
    final moved = event.position - start;
    if (moved.dx > 50 && moved.dy.abs() < 30) {
      _start = null;
      _scaffoldKey.currentState?.openDrawer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) => _start = event.position,
      onPointerMove: _onMove,
      onPointerUp: (_) => _start = null,
      onPointerCancel: (_) => _start = null,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(widget.title),
          elevation: 0,
          actions: widget.actions,
        ),
        drawer: appDrawer(context),
        body: widget.body,
        floatingActionButton: widget.floatingActionButton,
      ),
    );
  }
}
