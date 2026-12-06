import 'package:flutter/material.dart';

import '../config/app_flavor.dart';
import 'app_colors.dart';

export 'app_colors.dart';

abstract final class AppTheme {
  /// Primario que se pasa a [light]/[dark]: el color elegido en el ciclo
  /// tiene prioridad sobre el dinámico del sistema. Null = el por defecto,
  /// que es siempre el caso en la versión de GitHub (color fijo).
  static Color? effectivePrimary({Color? custom, Color? dynamic}) =>
      AppFlavor.hasThemeColors ? custom ?? dynamic : null;

  static ThemeData light({Color? dynamicPrimary}) =>
      _buildTheme(Brightness.light, dynamicPrimary: dynamicPrimary);

  static ThemeData dark({Color? dynamicPrimary}) =>
      _buildTheme(Brightness.dark, dynamicPrimary: dynamicPrimary);

  static ThemeData _buildTheme(Brightness brightness, {Color? dynamicPrimary}) {
    final isDark = brightness == Brightness.dark;
    final fallbackPrimary =
        dynamicPrimary ?? (isDark ? AppColors.darkPrimary : AppColors.primary);
    // Los neutros de AppColors están pensados para el verde por defecto: se
    // tiñen con el color elegido para que fondos, tarjetas y bordes no se
    // vean verdosos con otro tema
    Color neutral(Color base) => _tinted(base, fallbackPrimary);

    final fallbackScheme =
        ColorScheme.fromSeed(
          seedColor: fallbackPrimary,
          brightness: brightness,
        ).copyWith(
          primary: fallbackPrimary,
          // 💡 SOLUCIÓN HIGHLIGHT: Forzamos el color de selección para los Grids
          // Fondo de lo seleccionado: el color elegido, muy suave
          primaryContainer: isDark
              ? fallbackPrimary.withValues(alpha: 0.2)
              : Color.alphaBlend(
                  fallbackPrimary.withValues(alpha: 0.12),
                  Colors.white,
                ),
          onPrimary: isDark ? AppColors.darkOnPrimary : AppColors.onPrimary,
          secondary: isDark ? AppColors.darkAccent : AppColors.accent,
          tertiary: AppColors.success,
          error: AppColors.danger,
          // El rojo es el mismo en claro y oscuro: texto blanco encima (el
          // onError del tema oscuro generado es rojo oscuro, ilegible)
          onError: Colors.white,
          surface: isDark ? neutral(AppColors.darkSurface) : AppColors.surface,
          onSurface: neutral(isDark ? AppColors.darkText : AppColors.text),
          onSurfaceVariant: neutral(
            isDark ? AppColors.darkTextMuted : AppColors.textMuted,
          ),
          outline: neutral(isDark ? AppColors.darkOutline : AppColors.outline),
          outlineVariant: neutral(
            isDark ? AppColors.darkOutlineSoft : AppColors.outlineSoft,
          ),
        );

    final colorScheme = fallbackScheme;
    final surface = colorScheme.surface;
    final text = colorScheme.onSurface;
    final textMuted = colorScheme.onSurfaceVariant;
    final outline = colorScheme.outline;
    final background = neutral(
      isDark ? AppColors.darkBackground : AppColors.background,
    );
    final danger = colorScheme.error;

    return ThemeData(
      colorScheme: colorScheme,
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: ThemeData(
        brightness: brightness,
        colorScheme: colorScheme,
      ).textTheme.apply(bodyColor: text, displayColor: text),
      // Estilo moderno: superficies planas con borde fino, sin sombras
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: outline),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, space: 1),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: background,
        foregroundColor: text,
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        iconColor: textMuted,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: outline),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          side: BorderSide(color: outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: _inputBorder(outline),
        enabledBorder: _inputBorder(outline),
        focusedBorder: _inputBorder(colorScheme.primary, width: 2),
        errorBorder: _inputBorder(danger),
        focusedErrorBorder: _inputBorder(danger, width: 2),
        floatingLabelStyle: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 21,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(color: textMuted, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  /// [base] con el tono de [seed]: misma luz, saturación como mucho del 20 %
  /// (un matiz, no un color).
  static Color _tinted(Color base, Color seed) {
    final b = HSLColor.fromColor(base);
    final s = HSLColor.fromColor(seed);
    if (s.saturation < 0.05) return b.withSaturation(0).toColor();
    return b
        .withHue(s.hue)
        .withSaturation(b.saturation.clamp(0.0, 0.2))
        .toColor();
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
