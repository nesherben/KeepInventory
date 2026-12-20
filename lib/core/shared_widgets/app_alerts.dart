import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';

import '../services/feedback_service.dart';
import 'app_side_rail.dart';

/// Sonido que acompaña a un aviso (CORE-023; solo suena en Play).
enum AlertSound { save, delete, error, none }

abstract final class AppAlerts {
  static final Queue<_AlertTask> _queue = Queue<_AlertTask>();
  static bool _isShowing = false;
  static String? _showingMessage;

  /// Naranja oscuro: legible con texto blanco (el ámbar de stock no lo es).
  static const Color _warningBackground = Color(0xFFC25E00);

  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    AlertSound sound = AlertSound.save,
  }) {
    _play(sound);
    _enqueueAlert(
      context: context,
      message: message,
      icon: Icons.check_circle_outline,
      backgroundColor: Theme.of(context).colorScheme.tertiary,
      textColor: Colors.white,
      duration: duration,
    );
  }

  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    AlertSound sound = AlertSound.error,
  }) {
    _play(sound);
    _enqueueAlert(
      context: context,
      message: message,
      icon: Icons.error_outline,
      backgroundColor: Theme.of(context).colorScheme.error,
      textColor: Colors.white,
      duration: duration,
    );
  }

  /// Vibración y sonido del aviso. `none` cuando la acción ya dio su propia
  /// respuesta (p. ej. la venta o el tope de stock en la caja).
  static void _play(AlertSound sound) => switch (sound) {
    AlertSound.save => FeedbackService.save(),
    AlertSound.delete => FeedbackService.delete(),
    AlertSound.error => FeedbackService.error(),
    AlertSound.none => null,
  };

  static void showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    _enqueueAlert(
      context: context,
      message: message,
      icon: Icons.warning_amber_rounded,
      backgroundColor: _warningBackground,
      textColor: Colors.white,
      duration: duration,
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    _enqueueAlert(
      context: context,
      message: message,
      icon: Icons.info_outline,
      backgroundColor: Theme.of(context).colorScheme.primary,
      textColor: Theme.of(context).colorScheme.onPrimary,
      duration: duration,
    );
  }

  static void _enqueueAlert({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color backgroundColor,
    required Color textColor,
    required Duration duration,
  }) {
    // Mismo aviso ya visible o esperando: no se apila otro igual
    if (_showingMessage == message || _queue.any((t) => t.message == message)) {
      return;
    }
    _queue.add(
      _AlertTask(
        context: context,
        message: message,
        icon: icon,
        backgroundColor: backgroundColor,
        textColor: textColor,
        duration: duration,
      ),
    );

    _processQueue();
  }

  static void _processQueue() async {
    if (_isShowing || _queue.isEmpty) return;

    _isShowing = true;
    final task = _queue.removeFirst();
    _showingMessage = task.message;

    // Siempre en la capa superior: igual por encima de una hoja, un diálogo
    // o la pantalla, sin tapar el teclado ni los botones flotantes de abajo
    final overlay = task.context.mounted
        ? Overlay.maybeOf(task.context, rootOverlay: true) ??
              // Avisos sin pantalla propia: desde el contexto del navegador
              // no se ve su capa, que cuelga de él
              appNavigatorKey.currentState?.overlay
        : null;
    if (overlay != null) await _showToast(overlay, task);

    _showingMessage = null;
    _isShowing = false;
    _processQueue();
  }

  /// Cierra el aviso visible (p. ej. en tests o al salir de una pantalla).
  static void dismissCurrent() => _current?.call();
  static VoidCallback? _current;
}

/// Pinta [task] como una píldora que baja desde arriba y espera a que se
/// vaya: sola al acabarse su barra de tiempo, al tocarla o al deslizarla
/// hacia arriba. Mantener el dedo encima pausa el tiempo.
Future<void> _showToast(OverlayState overlay, _AlertTask task) {
  final done = Completer<void>();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _Toast(
      task: task,
      onGone: () {
        if (done.isCompleted) return;
        AppAlerts._current = null;
        entry.remove();
        done.complete();
      },
    ),
  );
  overlay.insert(entry);
  return done.future;
}

class _Toast extends StatefulWidget {
  const _Toast({required this.task, required this.onGone});

  final _AlertTask task;
  final VoidCallback onGone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with TickerProviderStateMixin {
  // Entrada (baja y crece un poco) y salida (sube y se desvanece)
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    reverseDuration: const Duration(milliseconds: 200),
  );

  // Tiempo que queda: la barra de abajo se vacía de 1 a 0
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: widget.task.duration,
  );
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    AppAlerts._current = _dismiss;
    _time.addStatusListener((status) {
      if (status == AnimationStatus.completed) _dismiss();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _enter.value = 1;
      } else {
        _enter.forward();
      }
      _time.forward();
    });
  }

  Future<void> _dismiss() async {
    if (_leaving) return;
    _leaving = true;
    _time.stop();
    if (mounted && !MediaQuery.disableAnimationsOf(context)) {
      await _enter.reverse();
    }
    widget.onGone();
  }

  void _pause() {
    if (!_leaving) _time.stop();
  }

  void _resume() {
    if (mounted && !_leaving && !_time.isCompleted) _time.forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final top = MediaQuery.paddingOf(context).top + 10;
    final slide = CurvedAnimation(
      parent: _enter,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    final iconPop = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.35, 1, curve: Curves.easeOutBack),
    );

    return Positioned(
      left: 12,
      right: 12,
      top: top,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: AnimatedBuilder(
            animation: slide,
            builder: (context, child) => Opacity(
              opacity: _enter.value,
              child: Transform.translate(
                offset: Offset(0, -24 * (1 - slide.value)),
                child: Transform.scale(
                  scale: 0.94 + 0.06 * slide.value,
                  child: child,
                ),
              ),
            ),
            child: Dismissible(
              key: ObjectKey(task),
              direction: DismissDirection.up,
              onDismissed: (_) {
                _leaving = true;
                widget.onGone();
              },
              child: Semantics(
                liveRegion: true,
                child: Listener(
                  onPointerDown: (_) => _pause(),
                  onPointerUp: (_) => _resume(),
                  onPointerCancel: (_) => _resume(),
                  child: Material(
                    color: task.backgroundColor,
                    elevation: 3,
                    shadowColor: Colors.black38,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _dismiss,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 13, 16, 11),
                            child: Row(
                              children: [
                                ScaleTransition(
                                  scale: iconPop,
                                  child: Icon(
                                    task.icon,
                                    color: task.textColor,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    task.message,
                                    style: TextStyle(
                                      color: task.textColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Barra del tiempo que le queda
                          AnimatedBuilder(
                            animation: _time,
                            builder: (context, _) => Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor: 1 - _time.value,
                                child: Container(
                                  height: 3,
                                  color: task.textColor.withValues(alpha: 0.55),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertTask {
  final BuildContext context;
  final String message;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final Duration duration;

  _AlertTask({
    required this.context,
    required this.message,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    required this.duration,
  });
}
