import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/core/services/feedback_service.dart';

// CORE-023: sonido solo en Play con «Sonidos»; vibración apagable en Play
void main() {
  setUp(() => FeedbackService.debugEvents = []);
  tearDown(() {
    FeedbackService.debugEvents = null;
    AppFlavor.debugStoreOverride = null;
    AppPreferences.soundsEnabled.value = true;
    AppPreferences.vibrationEnabled.value = true;
  });

  void all() {
    FeedbackService.tap();
    FeedbackService.limit();
    FeedbackService.success();
    FeedbackService.select();
  }

  test('Play con todo activo: vibra y suena (elegir, con el tic suave)', () {
    AppFlavor.debugStoreOverride = AppStore.play;
    all();
    expect(FeedbackService.debugEvents, [
      'tap:haptic',
      'tap:sound',
      'limit:haptic',
      'limit:sound',
      'success:haptic',
      'success:sound',
      'select:haptic',
      'select:sound',
    ]);
  });

  test('Play sin sonidos: solo vibra', () {
    AppFlavor.debugStoreOverride = AppStore.play;
    AppPreferences.soundsEnabled.value = false;
    FeedbackService.tap();
    FeedbackService.success();
    expect(FeedbackService.debugEvents, ['tap:haptic', 'success:haptic']);
  });

  test('Play sin vibración: solo suena', () {
    AppFlavor.debugStoreOverride = AppStore.play;
    AppPreferences.vibrationEnabled.value = false;
    FeedbackService.tap();
    FeedbackService.select();
    expect(FeedbackService.debugEvents, ['tap:sound', 'select:sound']);
  });

  test(
    'GitHub: nunca suena y siempre vibra, aunque haya ajustes guardados',
    () {
      AppFlavor.debugStoreOverride = AppStore.github;
      AppPreferences.vibrationEnabled.value = false;
      all();
      expect(FeedbackService.debugEvents, [
        'tap:haptic',
        'limit:haptic',
        'success:haptic',
        'select:haptic',
      ]);
    },
  );

  test('guardar, borrar, error e interruptor suenan en Play', () {
    AppFlavor.debugStoreOverride = AppStore.play;
    FeedbackService.save();
    FeedbackService.delete();
    FeedbackService.error();
    FeedbackService.toggle();
    expect(FeedbackService.debugEvents, [
      'save:haptic',
      'save:sound',
      'delete:haptic',
      'delete:sound',
      'error:haptic',
      'error:sound',
      'toggle:haptic',
      'toggle:sound',
    ]);
  });
}
