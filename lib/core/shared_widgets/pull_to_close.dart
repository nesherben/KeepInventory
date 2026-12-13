import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

/// Ruta de [PullToCloseScreen]: sube desde abajo y baja al cerrar, con los
/// tiempos y la curva de las hojas de las demás tarjetas (DASH-017).
class PullToCloseRoute<T> extends PageRouteBuilder<T> {
  PullToCloseRoute({
    required BuildContext context,
    required WidgetBuilder builder,
  }) : _reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false,
       super(
         // Es modal: detrás se sigue viendo la pantalla anterior
         opaque: false,
         barrierColor: Colors.black54,
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: (context, animation, _, child) =>
             SlideTransition(position: _slide.animate(animation), child: child),
       );

  static final _slide = Tween(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).chain(CurveTween(curve: Easing.legacyDecelerate));

  final bool _reduce;

  @override
  Duration get transitionDuration =>
      _reduce ? Duration.zero : const Duration(milliseconds: 250);

  @override
  Duration get reverseTransitionDuration =>
      _reduce ? Duration.zero : const Duration(milliseconds: 200);
}

/// Pantalla modal que se cierra tirando hacia abajo (DASH-017): desde la
/// cabecera, o desde cualquier punto si la lista está arriba del todo (las
/// listas de dentro deben usar [physicsOf]). Deja ver un poco de la pantalla
/// de detrás y cierra con `maybePop`.
class PullToCloseScreen extends StatefulWidget {
  const PullToCloseScreen({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  final Widget title;
  final List<Widget> actions;
  final Widget body;

  /// Física que, en lo alto de la lista, cede el gesto hacia abajo al panel.
  static ScrollPhysics? physicsOf(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_PullScope>();
    return scope == null ? null : _PullPhysics(scope);
  }

  @override
  State<PullToCloseScreen> createState() => _PullToCloseScreenState();
}

class _PullToCloseScreenState extends State<PullToCloseScreen>
    with SingleTickerProviderStateMixin {
  static const double _handleHeight = 20;

  /// Desplazamiento hacia abajo, en píxeles.
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  VelocityTracker? _velocity;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  /// Aplica [delta] al panel y devuelve lo que no ha usado (al volver a subir
  /// el dedo, lo que sobra desplaza la lista).
  double _drag(double delta) {
    final next = _offset.value + delta;
    _offset.value = math.max(0, next);
    return math.min(0, next);
  }

  Future<void> _release(PointerUpEvent event) async {
    final speed = _velocity?.getVelocity().pixelsPerSecond.dy ?? 0;
    _velocity = null;
    if (_offset.value <= 0) return;
    final far = math.min(120.0, (context.size?.height ?? 640) * 0.25);
    final close = speed > 700 || (_offset.value > far && speed > -300);
    if (close) {
      final route = ModalRoute.of(context);
      await Navigator.maybePop(context);
      if (!mounted || !(route?.isActive ?? false)) return;
    }
    _settle();
  }

  void _settle() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _offset.value = 0;
      return;
    }
    _offset.animateTo(
      0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final header = PreferredSize(
      preferredSize: const Size.fromHeight(_handleHeight + kToolbarHeight),
      child: Column(
        children: [
          SizedBox(
            height: _handleHeight,
            child: Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          AppBar(
            primary: false,
            leading: IconButton(
              icon: const Icon(Icons.close),
              tooltip: context.l10n.close,
              onPressed: () => Navigator.maybePop(context),
            ),
            title: widget.title,
            actions: widget.actions,
          ),
        ],
      ),
    );
    return Listener(
      onPointerDown: (e) {
        _velocity = VelocityTracker.withKind(e.kind)
          ..addPosition(e.timeStamp, e.position);
      },
      onPointerMove: (e) => _velocity?.addPosition(e.timeStamp, e.position),
      onPointerUp: _release,
      onPointerCancel: (_) {
        _velocity = null;
        if (_offset.value > 0) _settle();
      },
      child: AnimatedBuilder(
        animation: _offset,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, _offset.value), child: child),
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.viewPaddingOf(context).top + 8,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: _PullScope(
                drag: _drag,
                atRest: () => _offset.value <= 0,
                // Cabecera y zonas sin lista (sin datos); las listas se quedan
                // con el gesto y lo ceden ellas mismas
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (d) => _drag(d.delta.dy),
                  child: Scaffold(appBar: header, body: widget.body),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PullScope extends InheritedWidget {
  const _PullScope({
    required this.drag,
    required this.atRest,
    required super.child,
  });

  final double Function(double delta) drag;
  final bool Function() atRest;

  @override
  bool updateShouldNotify(_PullScope oldWidget) => false;
}

class _PullPhysics extends AlwaysScrollableScrollPhysics {
  const _PullPhysics(this.scope, {super.parent});

  final _PullScope scope;

  @override
  _PullPhysics applyTo(ScrollPhysics? ancestor) =>
      _PullPhysics(scope, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final atTop = position.pixels <= position.minScrollExtent;
    // Con el panel ya desplazado, subir el dedo lo devuelve antes de mover la
    // lista
    if (!scope.atRest() || (atTop && offset > 0)) offset = scope.drag(offset);
    return super.applyPhysicsToUserOffset(position, offset);
  }
}
