import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Si Android frena el trabajo de la app en segundo plano (y con él la copia
/// de las 00:00, BKP-016) y el acceso a su pantalla de ajustes.
class BackgroundLimitsService {
  const BackgroundLimitsService._();

  static const _device = MethodChannel('com.example.keepinventory/device');

  /// Noches sin revisar que se toleran: el móvil pudo estar apagado.
  static const _tolerance = Duration(hours: 48);

  /// El usuario o el sistema tienen la app «restringida» en batería.
  static Future<bool> isRestricted() async {
    try {
      return await _device.invokeMethod<bool>('backgroundRestricted') ?? false;
    } catch (e) {
      debugPrint('No se pudo leer el ahorro de batería: $e');
      return false;
    }
  }

  /// Ficha de la app en los ajustes de Android (desde ahí, «Batería»).
  static Future<bool> openAppSettings() async {
    try {
      return await _device.invokeMethod<bool>('openAppSettings') ?? false;
    } catch (e) {
      debugPrint('No se pudieron abrir los ajustes: $e');
      return false;
    }
  }

  /// La revisión de las 00:00 lleva más de dos días sin hacerse: algunos
  /// móviles la frenan sin marcar la app como restringida. [since] es la
  /// última revisión o, si no hubo, cuándo se activó la copia automática.
  static bool isOverdue({required int? since, required DateTime now}) =>
      since != null &&
      now.difference(DateTime.fromMillisecondsSinceEpoch(since)) > _tolerance;
}
