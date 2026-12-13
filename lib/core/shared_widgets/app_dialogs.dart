import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'origin_transition.dart';

/// Como `showDialog`, pero el diálogo entra fundido y creciendo un poco
/// (CORE-023) en vez de solo fundido. Sin animaciones del sistema, al momento.
/// Con [origin] (la clave de un botón de añadir), crece desde él (CORE-027).
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  GlobalKey? origin,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  // Igual que showDialog: el diálogo hereda los temas de donde se abre
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  if (origin != null) {
    return navigator.push<T>(
      OriginDialogRoute<T>(
        context: context,
        origin: origin,
        barrierDismissible: barrierDismissible,
        pageBuilder: (context) =>
            themes.wrap(SafeArea(child: Builder(builder: builder))),
      ),
    );
  }
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return navigator.push<T>(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black54,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: reduce
          ? Duration.zero
          : const Duration(milliseconds: 260),
      pageBuilder: (context, _, _) =>
          themes.wrap(SafeArea(child: Builder(builder: builder))),
      transitionBuilder: (context, animation, _, child) {
        final grow = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween(begin: 0.9, end: 1.0).animate(grow),
            child: child,
          ),
        );
      },
    ),
  );
}

/// Icono de aviso de los diálogos de borrar: rojo y con una pequeña sacudida
/// al aparecer, para que se note que la acción no se puede deshacer.
class DeleteWarningIcon extends StatefulWidget {
  const DeleteWarningIcon({super.key, this.icon = Icons.delete_outline});

  final IconData icon;

  @override
  State<DeleteWarningIcon> createState() => _DeleteWarningIconState();
}

class _DeleteWarningIconState extends State<DeleteWarningIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) {
        _shake.forward();
      }
    });
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        // Empieza tras la entrada del diálogo; 3 vaivenes que se apagan
        final t = const Interval(0.3, 1).transform(_shake.value);
        final angle = math.sin(t * math.pi * 6) * 0.22 * (1 - t);
        return Transform.rotate(angle: angle, child: child);
      },
      child: Icon(widget.icon, color: color, size: 32),
    );
  }
}
