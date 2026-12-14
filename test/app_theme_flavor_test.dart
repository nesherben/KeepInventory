import 'dart:math' as math;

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

  test('CORE-033 barra de Android con el tema de la app', () {
    final dark = AppTheme.systemBars(AppTheme.dark());
    expect(
      dark.systemNavigationBarColor,
      AppTheme.dark().scaffoldBackgroundColor,
    );
    expect(dark.systemNavigationBarIconBrightness, Brightness.light);
    final light = AppTheme.systemBars(AppTheme.light());
    expect(
      light.systemNavigationBarColor,
      AppTheme.light().scaffoldBackgroundColor,
    );
    expect(light.systemNavigationBarIconBrightness, Brightness.dark);
    // Sin el velo de Android, que sigue el tema del sistema
    expect(dark.systemNavigationBarContrastEnforced, isFalse);
    expect(light.systemNavigationBarContrastEnforced, isFalse);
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
      expect(
        AppDrawer.customThemeNotifier.value,
        AppDrawer.colorForKey('blue'),
      );
    });
  });

  test(
    'CORE-007: todos los colores se leen bien (4,5:1) en claro y oscuro',
    () {
      double contrast(Color a, Color b) {
        final la = a.computeLuminance(), lb = b.computeLuminance();
        return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
      }

      for (final key in AppDrawer.themeColorKeys.where((k) => k != 'default')) {
        final light = AppTheme.light(dynamicPrimary: AppDrawer.colorForKey(key))
            .colorScheme;
        final dark = AppTheme.dark(
          dynamicPrimary: AppDrawer.colorForKey(key, dark: true),
        ).colorScheme;
        expect(
          contrast(light.primary, Colors.white),
          greaterThanOrEqualTo(4.5),
          reason: '$key en claro',
        );
        expect(
          contrast(light.onPrimary, light.primary),
          greaterThanOrEqualTo(4.5),
          reason: '$key botón claro',
        );
        expect(
          contrast(dark.primary, dark.surface),
          greaterThanOrEqualTo(4.5),
          reason: '$key en oscuro',
        );
        expect(
          contrast(dark.onPrimary, dark.primary),
          greaterThanOrEqualTo(4.5),
          reason: '$key botón oscuro',
        );
      }
    },
  );
}
