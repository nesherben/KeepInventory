import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/app_flavor.dart';
import 'app_colors.dart';

export 'app_colors.dart';

abstract final class AppTheme {
  /// Primario que se pasa a [light]/[dark]: el color elegido en el ciclo
  /// tiene prioridad sobre el dinámico del sistema. Null = el por defecto,
  /// que es siempre el caso en la versión de GitHub (color fijo).
  static Color? effectivePrimary({Color? custom, Color? dynamic}) =>
      AppFlavor.hasThemeColors ? custom ?? dynamic : null;

  /// Barras de Android con el tema que muestra la app, no el del sistema
  /// (CORE-033). La de estado la sigue llevando cada `AppBar`.
  static SystemUiOverlayStyle systemBars(ThemeData theme) {
    final icons = theme.brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: theme.brightness,
      systemNavigationBarColor: theme.scaffoldBackgroundColor,
      systemNavigationBarIconBrightness: icons,
      // Sin el velo de Android, que sigue el tema del sistema
      systemNavigationBarContrastEnforced: false,
    );
  }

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
    Color neutral(Color base) => _tinted(base, fallbackPrimary, isDark);

    final fallbackScheme =
        ColorScheme.fromSeed(
          seedColor: fallbackPrimary,
          brightness: brightness,
        ).copyWith(
          // En claro, texto e iconos con un tono legible sobre blanco del
          // mismo color (los pastel del sistema se oscurecen lo justo)
          primary: isDark ? fallbackPrimary : legibleOnWhite(fallbackPrimary),
          // Fondo de lo seleccionado: el color elegido, muy suave (el pastel
          // se nota más aquí)
          primaryContainer: isDark
              ? fallbackPrimary.withValues(alpha: 0.2)
              : Color.alphaBlend(
                  // Pastel de Ajustes: se nota más; el resto, como siempre
                  fallbackPrimary.withValues(
                    alpha: fallbackPrimary.computeLuminance() > 0.3
                        ? 0.45
                        : 0.12,
                  ),
                  Colors.white,
                ),
          // En oscuro, lo que va sobre el color (bolita de los interruptores,
          // ✓ de las casillas, texto de los botones) es tinta oscura sin
          // tono: el verde fijo de antes teñía todo con cualquier color
          onPrimary: isDark
              ? HSLColor.fromColor(AppColors.darkOnPrimary)
                    .withSaturation(0)
                    .toColor()
              : _onLightPrimary(legibleOnWhite(fallbackPrimary)),
          // Filtros y pestañas elegidos: el mismo color, no el secundario que
          // genera Material (con el gris salían azules)
          secondaryContainer: isDark
              ? Color.alphaBlend(
                  fallbackPrimary.withValues(alpha: 0.26),
                  neutral(AppColors.darkSurface),
                )
              : _soft(fallbackPrimary),
          onSecondaryContainer: neutral(
            isDark ? AppColors.darkText : AppColors.text,
          ),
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
      // Cambio de pantalla «fade through» de Material (CORE-023)
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeThroughPageTransitionsBuilder(),
        },
      ),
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
      // Menús desplegables: como las tarjetas, con borde fino, y debajo de su
      // botón para no taparlo. La sombra es mínima: solo los separa del fondo
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.6 : 0.25),
        position: PopupMenuPosition.under,
        menuPadding: const EdgeInsets.symmetric(vertical: 6),
        iconColor: textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: outline),
        ),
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

  /// Contraste WCAG entre dos colores (1–21).
  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  /// El mismo color, oscurecido lo justo para leerse sobre blanco (4,5:1).
  /// Los colores ya legibles, como el verde por defecto, no cambian.
  /// Lo usa también la muestra de Ajustes para enseñar el color real.
  static Color legibleOnWhite(Color color) {
    var hsl = HSLColor.fromColor(color);
    if (_contrast(hsl.toColor(), Colors.white) >= 4.5) return color;
    // Al oscurecer también baja la saturación: tono sobrio, no chillón. Los
    // amarillos, además, van hacia el dorado: oscurecidos tal cual son oliva
    hsl = hsl.withSaturation(math.min(hsl.saturation, 0.5));
    if (hsl.hue > 40 && hsl.hue < 75) {
      hsl = hsl.withHue(40).withSaturation(math.min(hsl.saturation * 1.4, 0.7));
    }
    while (_contrast(hsl.toColor(), Colors.white) < 4.5 &&
        hsl.lightness > 0.05) {
      hsl = hsl.withLightness(hsl.lightness - 0.02);
    }
    return hsl.toColor();
  }

  /// Texto sobre el color principal en tema claro: blanco con los colores
  /// intensos; oscuro con los muy claros (lo que contraste más).
  static Color _onLightPrimary(Color primary) {
    const dark = Color(0xFF1C1B1F);
    return _contrast(primary, AppColors.onPrimary) >= _contrast(primary, dark)
        ? AppColors.onPrimary
        : dark;
  }

  /// Degradado de la tarjeta de caja: de un tono más oscuro al color
  /// principal. Lleva texto blanco, que se lee bien en todo el fondo, en claro
  /// y en oscuro (CORE-035).
  static List<Color> cashGradient(Color primary, Brightness theme) {
    final end = HSLColor.fromColor(legibleOnWhite(primary));
    final darker = theme == Brightness.light ? 0.06 : 0.12;
    return [
      end.withLightness(math.max(0, end.lightness - darker)).toColor(),
      end.toColor(),
    ];
  }

  /// Versión muy clara y limpia de [color], para el fondo de lo elegido.
  static Color _soft(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withSaturation(math.min(hsl.saturation, 0.45))
        .withLightness(0.88)
        .toColor();
  }

  /// [base] con el tono de [seed]: misma luz, saturación como mucho del 20 %
  /// (12 % en oscuro, donde se nota más): un matiz, no un color.
  static Color _tinted(Color base, Color seed, bool dark) {
    final b = HSLColor.fromColor(base);
    final s = HSLColor.fromColor(seed);
    if (s.saturation < 0.05) return b.withSaturation(0).toColor();
    return b
        .withHue(s.hue)
        .withSaturation(b.saturation.clamp(0.0, dark ? 0.12 : 0.2))
        .toColor();
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

/// Transición «fade through» de Material entre pantallas: la anterior se
/// desvanece rápido y la nueva aparece con un fundido y un leve zoom
/// (92 % → 100 %). Sin animación si el sistema pide quitarlas.
class FadeThroughPageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeThroughPageTransitionsBuilder();

  static final _fadeIn = CurveTween(
    curve: const Interval(0.3, 1, curve: Curves.easeOut),
  );
  static final _zoomIn = Tween<double>(begin: 0.92, end: 1).chain(
    CurveTween(curve: const Interval(0.3, 1, curve: Curves.easeOutCubic)),
  );
  static final _fadeOut = Tween<double>(
    begin: 1,
    end: 0,
  ).chain(CurveTween(curve: const Interval(0, 0.3, curve: Curves.easeIn)));

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    // Saliente: se desvanece mientras entra otra encima
    return FadeTransition(
      opacity: _fadeOut.animate(secondaryAnimation),
      child: FadeTransition(
        opacity: _fadeIn.animate(animation),
        child: ScaleTransition(scale: _zoomIn.animate(animation), child: child),
      ),
    );
  }
}
