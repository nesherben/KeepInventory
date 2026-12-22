import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_drawer.dart';
import 'package:keepinventory/core/theme/app_theme.dart';

// CORE-035: contraste de 4,5:1 en claro y en oscuro
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  for (final theme in Brightness.values) {
    final surface = theme == Brightness.dark
        ? AppColors.darkSurface
        : AppColors.surface;
    test('avisos e historial legibles en ${theme.name}', () {
      for (final color in [
        AppColors.warningFor(theme),
        AppColors.successFor(theme),
        AppColors.infoFor(theme),
        AppColors.dangerFor(theme),
      ]) {
        expect(contrast(color, surface), greaterThanOrEqualTo(4.5));
      }
      // Los − y + van sobre un recuadro teñido con su propio color
      final warning = AppColors.warningFor(theme);
      final box = Color.alphaBlend(warning.withValues(alpha: 0.08), surface);
      expect(contrast(warning, box), greaterThanOrEqualTo(4.5));
    });
  }

  for (final theme in Brightness.values) {
    final dark = theme == Brightness.dark;
    test('tarjeta de caja en ${theme.name}: blanco legible con todo color', () {
      for (final color in [
        dark ? AppColors.darkPrimary : AppColors.primary,
        for (final key in AppDrawer.themeColorKeys)
          ?AppDrawer.colorForKey(key, dark: dark),
        // Color del sistema, muy saturado
        const Color(0xFFB0C6FF),
      ]) {
        for (final c in AppTheme.cashGradient(color, theme)) {
          expect(
            contrast(c, Colors.white),
            greaterThanOrEqualTo(4.5),
            reason: '$color',
          );
        }
      }
    });
  }

  test('en claro, el color principal se lee como texto y con texto encima', () {
    for (final color in [
      null,
      for (final key in AppDrawer.themeColorKeys) ?AppDrawer.colorForKey(key),
    ]) {
      final colors = AppTheme.light(dynamicPrimary: color).colorScheme;
      expect(
        contrast(colors.primary, colors.surface),
        greaterThanOrEqualTo(4.5),
        reason: '$color',
      );
      expect(
        contrast(colors.primary, colors.onPrimary),
        greaterThanOrEqualTo(4.5),
        reason: '$color',
      );
    }
  });

  test('filtro o pestaña elegidos: el texto se lee con todos los colores', () {
    for (final dark in [false, true]) {
      for (final color in [
        null,
        for (final key in AppDrawer.themeColorKeys)
          ?AppDrawer.colorForKey(key, dark: dark),
      ]) {
        final colors =
            (dark
                    ? AppTheme.dark(dynamicPrimary: color)
                    : AppTheme.light(dynamicPrimary: color))
                .colorScheme;
        expect(
          contrast(colors.secondaryContainer, colors.onSecondaryContainer),
          greaterThanOrEqualTo(4.5),
          reason: '$color',
        );
      }
    }
  });

  test('tarjeta de caja en claro: acaba en el color principal', () {
    expect(
      AppTheme.cashGradient(AppColors.primary, Brightness.light).last,
      AppColors.primary,
    );
  });
}
