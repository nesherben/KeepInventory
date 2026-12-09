import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../config/app_flavor.dart';
import 'app_preferences.dart';

/// Respuesta al toque (CORE-023): vibración breve (con tacto propio por
/// acción en móviles con motor háptico avanzado) y, solo en Play con
/// «Sonidos» activo, un sonido corto por el canal de sonidos del sistema.
/// Las pantallas llaman al evento, nunca a `HapticFeedback` ni al audio.
class FeedbackService {
  FeedbackService._();

  static const _sounds = MethodChannel('com.example.keepinventory/feedback');
  static const _haptics = MethodChannel('com.example.keepinventory/haptics');

  /// Eventos registrados en tests (`'tap:sound'`, `'limit:haptic'`…).
  @visibleForTesting
  static List<String>? debugEvents;

  /// Añadir algo o cambiar una cantidad.
  static void tap() => _emit('tap', HapticFeedback.selectionClick);

  /// Pulsar más allá del límite (stock 0, cantidad mínima…).
  /// Suena igual que el error (el «bzz bzz» grave).
  static void limit() =>
      _emit('limit', HapticFeedback.lightImpact, soundName: 'error');

  /// Acción completada (venta registrada).
  static void success() => _emit('success', HapticFeedback.mediumImpact);

  /// Algo guardado (producto, pack, oferta, ajuste…).
  static void save() => _emit('save', HapticFeedback.lightImpact);

  /// Algo borrado.
  static void delete() => _emit('delete', HapticFeedback.mediumImpact);

  /// Error: doble tono grave y vibración de rechazo.
  static void error() => _emit('error', HapticFeedback.heavyImpact);

  /// Interruptor encendido/apagado.
  static void toggle() => _emit('toggle', HapticFeedback.selectionClick);

  /// Elegir categoría, pestaña, filtro u opción del menú: vibración ligera y
  /// un tic suave (el clic corto del interruptor).
  static void select() =>
      _emit('select', HapticFeedback.selectionClick, soundName: 'toggle');

  /// Botón «?» que repite la guía: vibración ligera y un «shhh» de arena.
  static void guide() =>
      _emit('select', HapticFeedback.selectionClick, soundName: 'guide');

  /// Ojo del modo privacidad: vibración de interruptor y burbujas.
  static void privacy() =>
      _emit('toggle', HapticFeedback.selectionClick, soundName: 'privacy');

  static void _emit(
    String name,
    Future<void> Function() fallback, {
    bool sound = true,
    String? soundName,
  }) {
    // En GitHub no hay ajustes: siempre vibra y nunca suena
    final withHaptic =
        !AppFlavor.isPlay || AppPreferences.vibrationEnabled.value;
    final withSound =
        sound && AppFlavor.isPlay && AppPreferences.soundsEnabled.value;
    final events = debugEvents;
    if (events != null) {
      if (withHaptic) events.add('$name:haptic');
      if (withSound) events.add('$name:sound');
      return;
    }
    // Nunca lanza ni se espera: el toque no debe retrasarse por esto
    if (withHaptic) {
      _haptics
          .invokeMethod<void>('play', {'name': name})
          .catchError((_) => fallback());
    }
    if (withSound) {
      _sounds
          .invokeMethod<void>('play', {'name': soundName ?? name})
          .catchError((_) {});
    }
  }
}
