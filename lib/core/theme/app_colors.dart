import 'package:flutter/material.dart';

/// Colores con significado propio (aviso, éxito…), legibles en claro y oscuro.
abstract final class AppColors {
  /// Verde de la app: con 5,3:1 sobre blanco, para leerse al sol (CORE-035).
  static const primary = Color(0xFF00796B);
  static const primaryDark = Color(0xFF00695C);
  static const primarySoft = Color(0xFFE0F2F1);

  static const background = Color(0xFFF6F8F7);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF1F5F3);

  static const text = Color(0xFF18312D);
  static const textMuted = Color(0xFF52615D);
  static const textSubtle = Color(0xFF6B7773);
  static const outline = Color(0xFFD6DEDB);
  static const outlineSoft = Color(0xFFE7ECEA);

  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFD32F2F);
  static const info = Color(0xFF1976D2);
  static const accent = Color(0xFFFFB300);

  // Los mismos colores como texto o icono que se pulsa: con contraste de
  // 4,5:1 sobre el fondo de cada tema (CORE-035)
  static Color warningFor(Brightness theme) =>
      theme == Brightness.dark ? warning : const Color(0xFFA34A07);
  static Color successFor(Brightness theme) =>
      theme == Brightness.dark ? const Color(0xFF81C784) : success;
  static Color infoFor(Brightness theme) =>
      theme == Brightness.dark ? const Color(0xFF64B5F6) : info;
  static Color dangerFor(Brightness theme) =>
      theme == Brightness.dark ? const Color(0xFFEF9A9A) : danger;

  static const onPrimary = Colors.white;
  static const onSurface = text;

  static const darkBackground = Color(0xFF101816);
  static const darkSurface = Color(0xFF18221F);
  static const darkSurfaceMuted = Color(0xFF22302B);
  static const darkText = Color(0xFFE7F0EC);
  static const darkTextMuted = Color(0xFFB8C8C2);
  static const darkTextSubtle = Color(0xFF93A49E);
  static const darkOutline = Color(0xFF40504A);
  static const darkOutlineSoft = Color(0xFF2C3A35);
  static const darkPrimary = Color(0xFF80CBC4);
  static const darkOnPrimary = Color(0xFF003731);
  static const darkAccent = Color(0xFFFFCA58);
}
