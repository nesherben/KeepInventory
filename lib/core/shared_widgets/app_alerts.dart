import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';

import '../services/feedback_service.dart';

/// Sonido que acompaña a un aviso (CORE-023; solo suena en Play).
enum AlertSound { save, delete, error, none }

abstract final class AppAlerts {
  static final Queue<_AlertTask> _queue = Queue<_AlertTask>();
  static bool _isShowing = false;
  static Timer? _dismissTimer; // 💡 Timer de control absoluto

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

    if (!task.context.mounted) {
      _isShowing = false;
      _processQueue();
      return;
    }

    // Desde una hoja o un diálogo el SnackBar saldría en el Scaffold de
    // debajo, tapado por la hoja: ahí se pinta en la capa superior.
    final overlay = Overlay.maybeOf(task.context, rootOverlay: true);
    if (ModalRoute.of(task.context) is PopupRoute && overlay != null) {
      await _showOnTop(overlay, task);
      _isShowing = false;
      _processQueue();
      return;
    }

    final messenger = ScaffoldMessenger.of(task.context);

    // Mostramos el SnackBar
    messenger.showSnackBar(
      SnackBar(
        elevation: 2,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: task.backgroundColor,
        duration: task.duration,
        content: Row(
          children: [
            Icon(task.icon, color: task.textColor, size: 24),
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
        action: SnackBarAction(
          label: MaterialLocalizations.of(task.context).okButtonLabel,
          textColor: task.textColor.withValues(alpha: 0.7),
          onPressed: () {
            _dismissTimer?.cancel();
            messenger.hideCurrentSnackBar();
          },
        ),
      ),
    );

    // 💡 FORZAMOS EL AUTO-DISMISS EXACTO:
    // Creamos un temporizador estricto que oculta el snackbar por las malas al cumplirse la duración
    _dismissTimer?.cancel();
    _dismissTimer = Timer(task.duration, () {
      try {
        messenger.hideCurrentSnackBar();
      } catch (_) {}
    });

    // Esperamos a que termine el tiempo de la tarea actual antes de liberar la cola
    await Future.delayed(task.duration + const Duration(milliseconds: 200));

    _isShowing = false;
    _processQueue();
  }
}

Future<void> _showOnTop(OverlayState overlay, _AlertTask task) async {
  late final OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 16,
      right: 16,
      top: MediaQuery.paddingOf(context).top + 12,
      child: Material(
        elevation: 4,
        color: task.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: remove,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(task.icon, color: task.textColor, size: 24),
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
        ),
      ),
    ),
  );
  overlay.insert(entry);
  await Future<void>.delayed(task.duration);
  remove();
  await Future<void>.delayed(const Duration(milliseconds: 200));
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
