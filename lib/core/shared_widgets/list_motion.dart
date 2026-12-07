import 'package:flutter/material.dart';

/// Movimiento de las listas (CORE-023): al abrir la pantalla los elementos
/// visibles entran en cascada, un elemento nuevo aparece fundido y uno que
/// se borra sale deslizándose y plegándose antes de quitarlo.
///
/// Cada pantalla tiene uno y envuelve sus elementos con [item]; antes de
/// borrar, `await motion.leave(ids)`.
class ListMotion {
  /// Si un elemento añadido tarda más que esto en construirse (estaba fuera
  /// de la vista y se llega a él con scroll), aparece sin animación.
  static const _freshFor = Duration(milliseconds: 900);
  static const leaveDuration = Duration(milliseconds: 280);

  Set<Object>? _ids;
  final _addedAt = <Object, DateTime>{};
  int _batch = 0;
  final ValueNotifier<Set<Object>> _leaving = ValueNotifier(const {});

  /// Ids que se están yendo (para tests).
  Set<Object> get leaving => _leaving.value;

  /// Envuelve el elemento [id] en la posición [index] de la lista visible.
  Widget item({
    required Object id,
    required int index,
    required Widget child,
  }) => _MotionItem(
    key: ValueKey(('motion', id)),
    motion: this,
    id: id,
    index: index,
    child: child,
  );

  /// Indica los ids que tiene ahora la lista (llamar en cada build: es barato).
  void sync(Iterable<Object> ids) {
    final now = ids.toSet();
    final before = _ids;
    if (before != null &&
        before.length == now.length &&
        before.containsAll(now)) {
      return;
    }
    final added = before == null ? now : now.difference(before);
    final time = DateTime.now();
    for (final id in added) {
      _addedAt[id] = time;
    }
    _batch = added.length;
    _ids = now;
    // Los que ya no están dejan de irse
    if (_leaving.value.any((id) => !now.contains(id))) {
      _leaving.value = {..._leaving.value.where(now.contains)};
    }
  }

  /// Hace salir [ids] y espera a que terminen antes de borrarlos de verdad.
  Future<void> leave(BuildContext context, Iterable<Object> ids) async {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    _leaving.value = {..._leaving.value, ...ids};
    await Future<void>.delayed(leaveDuration);
  }

  /// Retardo de entrada del elemento, o null si debe salir sin animación.
  Duration? _entranceFor(Object id, int index) {
    final at = _addedAt.remove(id);
    if (at == null || DateTime.now().difference(at) > _freshFor) return null;
    // En cascada solo si entran varios a la vez (al abrir o recargar)
    return _batch > 1
        ? Duration(milliseconds: 40 * index.clamp(0, 8))
        : Duration.zero;
  }
}

class _MotionItem extends StatefulWidget {
  const _MotionItem({
    super.key,
    required this.motion,
    required this.id,
    required this.index,
    required this.child,
  });

  final ListMotion motion;
  final Object id;
  final int index;
  final Widget child;

  @override
  State<_MotionItem> createState() => _MotionItemState();
}

class _MotionItemState extends State<_MotionItem>
    with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    value: 1,
  );
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: ListMotion.leaveDuration,
  );
  double _start = 0;

  @override
  void initState() {
    super.initState();
    widget.motion._leaving.addListener(_onLeaving);
    final delay = widget.motion._entranceFor(widget.id, widget.index);
    if (delay != null) {
      // El retardo de la cascada va dentro de la propia animación
      const run = Duration(milliseconds: 340);
      final total = delay + run;
      _start = delay.inMicroseconds / total.inMicroseconds;
      _enter
        ..duration = total
        ..value = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (MediaQuery.disableAnimationsOf(context)) {
          _enter.value = 1;
        } else {
          _enter.forward();
        }
      });
    }
  }

  void _onLeaving() {
    final going = widget.motion._leaving.value.contains(widget.id);
    if (going && !_leave.isAnimating && _leave.value == 0) {
      _leave.forward();
    } else if (!going && _leave.value > 0) {
      _leave.value = 0;
    }
  }

  @override
  void dispose() {
    widget.motion._leaving.removeListener(_onLeaving);
    _enter.dispose();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enter = CurvedAnimation(
      parent: _enter,
      curve: Interval(_start, 1, curve: Curves.easeOutCubic),
    );
    final leave = CurvedAnimation(parent: _leave, curve: Curves.easeInCubic);
    return AnimatedBuilder(
      animation: Listenable.merge([_enter, _leave]),
      child: widget.child,
      builder: (context, child) {
        final out = leave.value;
        return Align(
          alignment: Alignment.topCenter,
          // Al irse se pliega para que los de abajo suban
          heightFactor:
              1 -
              Curves.easeInOut.transform(((out - 0.35) / 0.65).clamp(0.0, 1.0)),
          child: Opacity(
            opacity: (enter.value * (1 - out)).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(-48 * out, 18 * (1 - enter.value)),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
