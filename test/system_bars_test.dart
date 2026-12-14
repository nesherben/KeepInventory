import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/system_bars.dart';
import 'package:keepinventory/core/theme/app_theme.dart';

// CORE-033: franja bajo los tres botones, nada con gestos
void main() {
  final strip = find.byKey(const ValueKey('nav-bar-strip'));

  Future<void> pump(
    WidgetTester tester, {
    required double bottom,
    EdgeInsets gestures = EdgeInsets.zero,
    ThemeMode mode = ThemeMode.dark,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          viewPadding: EdgeInsets.only(bottom: bottom),
          systemGestureInsets: gestures,
        ),
        child: SystemBars(child: child!),
      ),
      home: const Scaffold(),
    ),
  );

  testWidgets('tres botones: franja con el fondo de la app', (tester) async {
    for (final (mode, theme) in [
      (ThemeMode.dark, AppTheme.dark()),
      (ThemeMode.light, AppTheme.light()),
    ]) {
      await pump(tester, bottom: 48, mode: mode);
      expect(tester.getSize(strip).height, 48);
      final box = tester.widget<ColoredBox>(
        find.descendant(of: strip, matching: find.byType(ColoredBox)),
      );
      expect(box.color, theme.scaffoldBackgroundColor.withValues(alpha: 0.9));
    }
  });

  testWidgets('con gestos no hay franja', (tester) async {
    await pump(
      tester,
      bottom: 24,
      gestures: const EdgeInsets.fromLTRB(30, 0, 30, 32),
    );
    expect(strip, findsNothing);
  });

  testWidgets('sin barra debajo no hay franja', (tester) async {
    await pump(tester, bottom: 0);
    expect(strip, findsNothing);
  });
}
