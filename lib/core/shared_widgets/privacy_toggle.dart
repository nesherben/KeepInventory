import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/app_preferences.dart';
import '../services/feedback_service.dart';

/// Coordina el cambio del modo privacidad con el gesto del ojo
/// ([BlinkingEyeIcon], DASH-005): el ojo reacciona al toque ([eyeClosed]) y
/// los importes cambian cuando el párpado se cierra, o nada más empezar a
/// abrirse; cada importe ([AmountText]) funde la cifra con «•••».
abstract final class PrivacyToggle {
  /// Estado que muestra el ojo (se adelanta a la preferencia guardada).
  static final ValueNotifier<bool> eyeClosed = _createEye();

  static ValueNotifier<bool> _createEye() {
    AppPreferences.privacyModeEnabled.addListener(_syncFromPrefs);
    return ValueNotifier(AppPreferences.privacyModeEnabled.value);
  }

  // Al ritmo del ojo: al cerrar, cuando el párpado casi ha bajado; al abrir,
  // enseguida
  static const hideSwapAt = Duration(milliseconds: 170);
  static const showSwapAt = Duration(milliseconds: 140);

  static Timer? _pending;

  static void _syncFromPrefs() {
    // Cambios que no vienen del ojo (p. ej. al cargar las preferencias)
    if (_pending == null) {
      eyeClosed.value = AppPreferences.privacyModeEnabled.value;
    }
  }

  /// Alterna la privacidad: el ojo al momento y los importes a su tiempo.
  static void toggle(BuildContext context) {
    final target = !eyeClosed.value;
    FeedbackService.privacy();
    eyeClosed.value = target;
    _pending?.cancel();
    _pending = null;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      unawaited(AppPreferences.setPrivacyModeEnabled(target));
      return;
    }
    _pending = Timer(target ? hideSwapAt : showSwapAt, () {
      _pending = null;
      unawaited(AppPreferences.setPrivacyModeEnabled(target));
    });
  }
}
