import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/core/services/background_limits_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// BKP-016: saber si la copia de las 00:00 corre con la app cerrada
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la revisión se guarda y sobrevive a volver a cargar', () async {
    await AppPreferences.recordNightCheck(1234, 'unchanged');
    AppPreferences.lastNightCheckAt = null;
    AppPreferences.lastNightCheckResult = null;
    await AppPreferences.load();
    expect(AppPreferences.lastNightCheckAt, 1234);
    expect(AppPreferences.lastNightCheckResult, 'unchanged');
  });

  test('al activar la copia se empieza a contar de nuevo', () async {
    await AppPreferences.recordNightCheck(1234, 'created');
    await AppPreferences.setAutoBackupEnabled(true);
    await AppPreferences.load();
    expect(AppPreferences.lastNightCheckAt, isNull);
    expect(AppPreferences.autoBackupSince, isNotNull);
  });

  test('solo avisa pasadas 48 horas sin revisar', () {
    final since = DateTime(2026, 12, 10).millisecondsSinceEpoch;
    bool overdue(DateTime now) =>
        BackgroundLimitsService.isOverdue(since: since, now: now);
    expect(overdue(DateTime(2026, 12, 11, 12)), isFalse);
    expect(overdue(DateTime(2026, 12, 12, 1)), isTrue);
    expect(
      BackgroundLimitsService.isOverdue(since: null, now: DateTime(2030)),
      isFalse,
    );
  });
}
