import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Barras de Android con el tema que muestra la app, aunque el sistema tenga
/// otro (CORE-033).
///
/// Desde Android 15 el color de la barra de navegación se ignora y queda
/// transparente: con los tres botones se pinta aquí una franja para que el
/// contenido que pasa por debajo no se mezcle con ellos. Con gestos no hace
/// falta y no se pinta nada.
class SystemBars extends StatelessWidget {
  const SystemBars({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gestures = MediaQuery.systemGestureInsetsOf(context);
    final height = MediaQuery.viewPaddingOf(context).bottom;
    // Solo la navegación por gestos reserva los laterales para «atrás»
    final threeButtons = gestures.left == 0 && gestures.right == 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars(theme),
      child: Stack(
        children: [
          Positioned.fill(child: child),
          if (threeButtons && height > 0)
            Positioned(
              key: const ValueKey('nav-bar-strip'),
              left: 0,
              right: 0,
              bottom: 0,
              height: height,
              child: IgnorePointer(
                child: ColoredBox(
                  color: theme.scaffoldBackgroundColor.withValues(alpha: 0.9),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
