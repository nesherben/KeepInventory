import 'dart:async';

import 'package:flutter/material.dart';

/// Texto de una sola línea.
///
/// - Si cabe en el ancho disponible, se ve como un [Text] normal.
/// - Si NO cabe, se desplaza hasta el final, vuelve al principio y repite
///   mientras esté en pantalla (SALES-022). Con «quitar animaciones» se queda
///   quieto y con «…».
class AutoScrollText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  /// Pausa antes de empezar y al llegar al final (antes de reiniciar).
  final Duration pause;

  /// Velocidad del desplazamiento en píxeles por segundo.
  final double velocity;

  const AutoScrollText(
    this.text, {
    super.key,
    this.style,
    this.pause = const Duration(seconds: 1),
    this.velocity = 40,
  });

  @override
  State<AutoScrollText> createState() => _AutoScrollTextState();
}

class _AutoScrollTextState extends State<AutoScrollText> {
  final ScrollController _controller = ScrollController();

  /// La pausa en curso. Se cancela al salir, para no dejar nada pendiente.
  Timer? _pause;
  bool _running = false;

  /// Cambia con cada texto: la pasada del anterior no sigue con el nuevo.
  int _turn = 0;

  @override
  void didUpdateWidget(covariant AutoScrollText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Otro texto en el mismo hueco (p. ej. al quitar un producto del
    // carrito): se empieza de nuevo desde el principio.
    if (oldWidget.text != widget.text) {
      _stop();
      if (_controller.hasClients) _controller.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _stop();
    _controller.dispose();
    super.dispose();
  }

  void _stop() {
    _turn++;
    _pause?.cancel();
    _running = false;
  }

  /// Arranca el bucle si el texto no cabe y no está ya en marcha.
  void _start() {
    if (!mounted || _running || !_overflows) return;
    _running = true;
    _pass(_turn);
  }

  bool get _overflows =>
      _controller.hasClients && _controller.position.maxScrollExtent > 0;

  void _pass(int turn) {
    _pause = Timer(widget.pause, () async {
      if (!_overflows) return _stop(); // Ahora cabe, o ya no se mueve
      final max = _controller.position.maxScrollExtent;
      await _controller.animateTo(
        max,
        duration: Duration(milliseconds: (max / widget.velocity * 1000).ceil()),
        curve: Curves.linear,
      );
      if (!mounted || turn != _turn) return;
      // Pausa al final, salto al principio y otra vez
      _pause = Timer(widget.pause, () {
        if (!_overflows) return _stop();
        _controller.jumpTo(0);
        _pass(turn);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(
        widget.text,
        style: widget.style,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());

    // Capa propia: al moverse solo se repinta el nombre, no la tarjeta
    return RepaintBoundary(
      child: SingleChildScrollView(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Text(
          widget.text,
          style: widget.style,
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
  }
}
