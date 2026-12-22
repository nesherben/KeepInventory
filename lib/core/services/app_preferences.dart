import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias del dispositivo. No viajan en las copias (para eso,
/// `app_meta`).
class AppPreferences {
  AppPreferences._();

  static const _privacyModeKey = 'privacy_mode_enabled';
  static const _tutorialSeenKey = 'tutorial_seen';
  static const _menuHintKey = 'menu_hint_shown';
  static const _coachSeenKey = 'coach_guides_seen';
  static const _railExpandedKey = 'side_rail_expanded';
  static const _autoBackupKey = 'auto_backup_enabled';
  static const _backupRiskKey = 'backup_risk_accepted';
  static const _lastLocalBackupKey = 'last_local_backup_at';
  static const _localSignatureKey = 'last_local_backup_signature';
  static const _lastDriveBackupKey = 'last_drive_backup_at';
  static const _driveSignatureKey = 'last_drive_backup_signature';
  static const _driveEmailKey = 'drive_account_email';
  static const _driveStatusKnownKey = 'drive_status_known';
  static const _driveStatusAccountKey = 'drive_status_account';
  static const _driveStatusBackupAtKey = 'drive_status_backup_at';
  static const _backupFailuresKey = 'backup_failures';
  static const _lastNightCheckKey = 'last_night_check_at';
  static const _lastNightCheckResultKey = 'last_night_check_result';
  static const _autoBackupSinceKey = 'auto_backup_since';
  static const _soundsKey = 'sounds_enabled';
  static const _vibrationKey = 'vibration_enabled';
  static const _themeModeKey = 'theme_mode';
  static const _paymentMethodsKey = 'payment_methods';
  static final ValueNotifier<bool> privacyModeEnabled = ValueNotifier(false);

  /// Si el usuario ya ha visto (o saltado) el tutorial de bienvenida.
  static bool tutorialSeen = false;

  /// Si ya se abrió solo el menú lateral para enseñar dónde empezar.
  static bool menuHintShown = false;

  /// Guías por pantalla (mini tutoriales) que ya se han visto. Van en las
  /// preferencias, nunca en la BD, para no entrar en las copias de seguridad.
  static final Set<String> coachSeen = {};

  /// Barra lateral de tablet: desplegada (con textos) o plegada (solo iconos).
  static final ValueNotifier<bool> railExpanded = ValueNotifier(false);

  /// Sonidos cortos al tocar (CORE-023); activados de serie.
  static final ValueNotifier<bool> soundsEnabled = ValueNotifier(true);

  /// Vibración al tocar (CORE-023); se puede quitar en Ajustes (Play).
  static final ValueNotifier<bool> vibrationEnabled = ValueNotifier(true);

  /// Tema claro/oscuro/automático (CORE-007, elegible solo en Play).
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(
    ThemeMode.system,
  );

  /// Métodos de pago además de efectivo activados en Ajustes (SALES-005),
  /// como `dbValue`. Null = todos (valor de serie).
  static final ValueNotifier<List<String>?> paymentMethods = ValueNotifier(
    null,
  );

  static bool isCoachSeen(String id) => coachSeen.contains(id);

  /// Copia local automática diaria activada.
  static bool autoBackupEnabled = false;

  /// El usuario ha aceptado los riesgos de no dar el permiso de archivos:
  /// no se vuelve a avisar.
  static bool backupRiskAccepted = false;

  /// Última copia local (ms desde epoch) y firma de la BD en ese momento.
  static int? lastLocalBackupAt;
  static String? lastLocalSignature;

  /// Última subida a Drive (ms desde epoch) y firma de la BD en ese momento.
  static int? lastDriveBackupAt;
  static String? lastDriveSignature;

  /// Cuenta de Google con la sesión iniciada (solo para mostrarla).
  static String? driveEmail;
  static final ValueNotifier<String?> driveEmailNotifier = ValueNotifier(null);
  static bool driveStatusKnown = false;
  static String? driveStatusAccount;
  static int? driveStatusBackupAt;

  static bool get hasCachedDriveStatus =>
      driveStatusKnown &&
      driveEmail != null &&
      driveStatusAccount == driveEmail;

  /// Copias automáticas fallidas seguidas (0 = la última salió bien).
  static int backupFailures = 0;

  /// Última vez que corrió la copia de las 00:00 con la app cerrada (ms desde
  /// epoch) y cómo acabó (nombre de `LocalBackupStatus`), BKP-016.
  static int? lastNightCheckAt;
  static String? lastNightCheckResult;

  /// Desde cuándo se espera la copia de las 00:00 (al activarla).
  static int? autoBackupSince;

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    // Otro isolate (la tarea de medianoche) pudo escribir: releer del disco
    await preferences.reload();
    autoBackupEnabled = preferences.getBool(_autoBackupKey) ?? false;
    backupRiskAccepted = preferences.getBool(_backupRiskKey) ?? false;
    lastLocalBackupAt = preferences.getInt(_lastLocalBackupKey);
    lastLocalSignature = preferences.getString(_localSignatureKey);
    lastDriveBackupAt = preferences.getInt(_lastDriveBackupKey);
    lastDriveSignature = preferences.getString(_driveSignatureKey);
    driveStatusKnown = preferences.getBool(_driveStatusKnownKey) ?? false;
    driveStatusAccount = preferences.getString(_driveStatusAccountKey);
    driveStatusBackupAt = preferences.getInt(_driveStatusBackupAtKey);
    driveEmail = preferences.getString(_driveEmailKey);
    driveEmailNotifier.value = driveEmail;
    backupFailures = preferences.getInt(_backupFailuresKey) ?? 0;
    lastNightCheckAt = preferences.getInt(_lastNightCheckKey);
    lastNightCheckResult = preferences.getString(_lastNightCheckResultKey);
    autoBackupSince = preferences.getInt(_autoBackupSinceKey);
    privacyModeEnabled.value = preferences.getBool(_privacyModeKey) ?? false;
    tutorialSeen = preferences.getBool(_tutorialSeenKey) ?? false;
    menuHintShown = preferences.getBool(_menuHintKey) ?? false;
    railExpanded.value = preferences.getBool(_railExpandedKey) ?? false;
    soundsEnabled.value = preferences.getBool(_soundsKey) ?? true;
    vibrationEnabled.value = preferences.getBool(_vibrationKey) ?? true;
    themeMode.value = ThemeMode.values.firstWhere(
      (m) => m.name == preferences.getString(_themeModeKey),
      orElse: () => ThemeMode.system,
    );
    paymentMethods.value = preferences.getStringList(_paymentMethodsKey);
    coachSeen
      ..clear()
      ..addAll(preferences.getStringList(_coachSeenKey) ?? const []);
  }

  static Future<void> setPrivacyModeEnabled(bool enabled) async {
    privacyModeEnabled.value = enabled;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_privacyModeKey, enabled);
  }

  static Future<void> setRailExpanded(bool expanded) async {
    railExpanded.value = expanded;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_railExpandedKey, expanded);
  }

  static Future<void> setSoundsEnabled(bool enabled) async {
    soundsEnabled.value = enabled;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_soundsKey, enabled);
  }

  static Future<void> setVibrationEnabled(bool enabled) async {
    vibrationEnabled.value = enabled;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_vibrationKey, enabled);
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeModeKey, mode.name);
  }

  static Future<void> setPaymentMethods(List<String> methods) async {
    paymentMethods.value = List.unmodifiable(methods);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_paymentMethodsKey, methods);
  }

  static Future<void> markMenuHintShown() async {
    menuHintShown = true;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_menuHintKey, true);
  }

  static Future<void> markCoachSeen(String id) async {
    if (!coachSeen.add(id)) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_coachSeenKey, coachSeen.toList());
  }

  /// Vuelve a mostrar todas las guías la próxima vez que se abra cada pantalla.
  static Future<void> resetCoachGuides() async {
    coachSeen.clear();
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_coachSeenKey);
  }

  static Future<void> markTutorialSeen() async {
    tutorialSeen = true;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_tutorialSeenKey, true);
  }

  static Future<void> setAutoBackupEnabled(bool enabled) async {
    autoBackupEnabled = enabled;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_autoBackupKey, enabled);
    if (enabled) await startNightCheckWait();
  }

  /// Empieza a contar desde ahora para saber si la copia de las 00:00 no llega
  /// a hacerse. Olvida la revisión anterior a haberla desactivado.
  static Future<void> startNightCheckWait() async {
    autoBackupSince = DateTime.now().millisecondsSinceEpoch;
    lastNightCheckAt = null;
    lastNightCheckResult = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_autoBackupSinceKey, autoBackupSince!);
    await preferences.remove(_lastNightCheckKey);
    await preferences.remove(_lastNightCheckResultKey);
  }

  /// Anota que la copia de las 00:00 ha corrido, haya copiado o no.
  static Future<void> recordNightCheck(int at, String result) async {
    lastNightCheckAt = at;
    lastNightCheckResult = result;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_lastNightCheckKey, at);
    await preferences.setString(_lastNightCheckResultKey, result);
  }

  static Future<void> setBackupRiskAccepted(bool accepted) async {
    backupRiskAccepted = accepted;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_backupRiskKey, accepted);
  }

  /// Anota una copia local hecha: cuándo y con qué estado de la BD.
  static Future<void> recordLocalBackup(int at, String signature) async {
    lastLocalBackupAt = at;
    lastLocalSignature = signature;
    backupFailures = 0;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_lastLocalBackupKey, at);
    await preferences.setString(_localSignatureKey, signature);
    await preferences.setInt(_backupFailuresKey, 0);
  }

  /// Anota una subida a Drive hecha: cuándo y con qué estado de la BD.
  static Future<void> recordDriveBackup(int at, String signature) async {
    lastDriveBackupAt = at;
    lastDriveSignature = signature;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_lastDriveBackupKey, at);
    await preferences.setString(_driveSignatureKey, signature);
  }

  static Future<void> recordDriveStatus({
    required String account,
    required int? backupAt,
  }) async {
    driveStatusKnown = true;
    driveStatusAccount = account;
    driveStatusBackupAt = backupAt;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_driveStatusKnownKey, true);
    await preferences.setString(_driveStatusAccountKey, account);
    if (backupAt == null) {
      await preferences.remove(_driveStatusBackupAtKey);
    } else {
      await preferences.setInt(_driveStatusBackupAtKey, backupAt);
    }
  }

  static Future<void> setDriveEmail(String? email) async {
    driveEmail = email;
    driveEmailNotifier.value = email;
    final preferences = await SharedPreferences.getInstance();
    if (email == null) {
      await preferences.remove(_driveEmailKey);
    } else {
      await preferences.setString(_driveEmailKey, email);
    }
  }

  static Future<void> recordBackupFailure() async {
    backupFailures++;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_backupFailuresKey, backupFailures);
  }
}
