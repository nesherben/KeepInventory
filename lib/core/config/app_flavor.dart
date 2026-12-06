import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;

/// Tienda desde la que se distribuye esta compilación.
enum AppStore { github, play }

/// Diferencias entre las versiones de GitHub y de Google Play. Se elige al
/// compilar con `--flavor github|play` (por defecto `github`, ver pubspec).
///
/// - GitHub: actualizador propio, copia en Documentos/KeepInventory con
///   "Acceso a todos los archivos", sin Drive.
/// - Play: la tienda actualiza, copia dentro de la app (más Android Auto
///   Backup), copia en Google Drive y sin pie de créditos (GitHub y donación).
class AppFlavor {
  const AppFlavor._();

  /// Fuerza una tienda en los tests; `null` usa la del flavor compilado.
  /// Solo se tiene en cuenta en debug (los tests).
  @visibleForTesting
  static AppStore? debugStoreOverride;

  /// Tienda fijada al compilar (`--flavor`). Al ser constante, en release el
  /// compilador elimina el código de la otra versión: el APK de Play no lleva
  /// el actualizador de GitHub ni el pie con GitHub y donación.
  static const AppStore _compiledStore = appFlavor == 'play'
      ? AppStore.play
      : AppStore.github;

  /// true en el APK de Play. Es constante (no admite [debugStoreOverride]):
  /// úsala en las condiciones del código que debe desaparecer del APK de Play
  /// (actualizador de GitHub, pie con GitHub y donación) para que el
  /// compilador lo elimine.
  static const bool isPlayBuild = _compiledStore == AppStore.play;

  static AppStore get store =>
      kDebugMode ? (debugStoreOverride ?? _compiledStore) : _compiledStore;

  static bool get isPlay => store == AppStore.play;

  /// Busca e instala actualizaciones desde GitHub Releases.
  static const bool hasSelfUpdater = !isPlayBuild;

  /// Colores del tema a elegir: dinámicos del sistema (Material You) y ciclo
  /// de colores al tocar la cabecera del menú. En GitHub el color es fijo
  /// (el verde azulado por defecto), para distinguirla de la de Play.
  static bool get hasThemeColors => isPlay;

  /// Copia de seguridad en Google Drive.
  static bool get hasDrive => isPlay;

  /// Copia en Documentos/KeepInventory con el permiso de todos los archivos.
  /// En Play no se declara ese permiso: la copia queda dentro de la app.
  static bool get usesSharedFolder => !isPlay;

  /// Pie del menú con autoría, enlace al código en GitHub y donación. En Play
  /// no aparece: la app es de pago y Play no admite cobros fuera de su sistema.
  static const bool showsCredits = !isPlayBuild;
}
