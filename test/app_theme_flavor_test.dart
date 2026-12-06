import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/shared_widgets/app_drawer.dart';
import 'package:keepinventory/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const custom = Colors.red;
  const dynamic = Colors.orange;

  tearDown(() {
    AppFlavor.debugStoreOverride = null;
    AppDrawer.customThemeNotifier.value = null;
  });

  group('CORE-007 versión GitHub: color fijo', () {
    setUp(() => AppFlavor.debugStoreOverride = AppStore.github);

    test('sin colores dinámicos ni elegidos: siempre el por defecto', () {
      expect(AppFlavor.hasThemeColors, isFalse);
      expect(
        AppTheme.effectivePrimary(custom: custom, dynamic: dynamic),
        isNull,
      );
      expect(AppTheme.effectivePrimary(dynamic: dynamic), isNull);
      expect(
        AppTheme.light(
          dynamicPrimary: AppTheme.effectivePrimary(dynamic: dynamic),
        ).colorScheme.primary,
        AppColors.primary,
      );
    });

    test('un color guardado de antes se ignora al arrancar', () async {
      SharedPreferences.setMockInitialValues({'selected_theme_key': 'red'});
      await AppDrawer.loadSavedTheme();
      expect(AppDrawer.customThemeNotifier.value, isNull);
    });
  });

  group('CORE-007 versión Play: colores a elegir', () {
    setUp(() => AppFlavor.debugStoreOverride = AppStore.play);

    test(
      'el color elegido manda sobre el dinámico, y si no hay, el dinámico',
      () {
        expect(AppFlavor.hasThemeColors, isTrue);
        expect(
          AppTheme.effectivePrimary(custom: custom, dynamic: dynamic),
          custom,
        );
        expect(AppTheme.effectivePrimary(dynamic: dynamic), dynamic);
        expect(AppTheme.effectivePrimary(), isNull);
      },
    );

    test('el color guardado se aplica al arrancar', () async {
      SharedPreferences.setMockInitialValues({'selected_theme_key': 'blue'});
      await AppDrawer.loadSavedTheme();
      expect(AppDrawer.customThemeNotifier.value, Colors.blue);
    });
  });
}
