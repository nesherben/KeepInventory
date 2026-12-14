import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// CORE-023: + / − responden; en el límite, sacudida sin cambiar el valor
void main() {
  setUp(() => FeedbackService.debugEvents = []);
  tearDown(() => FeedbackService.debugEvents = null);

  Future<void> pump(
    WidgetTester tester, {
    VoidCallback? onIncrement,
    VoidCallback? onDecrement,
    bool reduceMotion = false,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: Center(
            child: QuantityStepper(
              label: '0',
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
          ),
        ),
      ),
    ),
  );

  double labelX(WidgetTester tester) => tester.getCenter(find.text('0')).dx;

  testWidgets('botón activo: suma y da un tic', (tester) async {
    var added = 0;
    await pump(tester, onIncrement: () => added++);
    await tester.tap(find.byIcon(Icons.add));
    expect(added, 1);
    expect(FeedbackService.debugEvents, contains('tap:haptic'));
  });

  testWidgets('en el límite: sacude el número y avisa con golpe', (
    tester,
  ) async {
    await pump(tester, onIncrement: () {});
    final rest = labelX(tester);
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(labelX(tester), isNot(rest));
    await tester.pumpAndSettle();
    expect(labelX(tester), rest);
    expect(FeedbackService.debugEvents, contains('limit:haptic'));
    // TalkBack sigue viendo el botón desactivado
    expect(
      tester.getSemantics(find.bySemanticsLabel('Quitar uno')),
      isNot(matchesSemantics(isEnabled: true)),
    );
  });

  testWidgets('con animaciones reducidas no se mueve', (tester) async {
    await pump(tester, onIncrement: () {}, reduceMotion: true);
    final rest = labelX(tester);
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump(const Duration(milliseconds: 30));
    expect(labelX(tester), rest);
    expect(FeedbackService.debugEvents, contains('limit:haptic'));
  });

  // CORE-035: responde en 48 dp de alto, aunque el dibujo sea más bajo
  testWidgets('tocar justo encima o debajo del dibujo también cuenta', (
    tester,
  ) async {
    var added = 0;
    await pump(tester, onIncrement: () => added++);
    final center = tester.getCenter(find.byIcon(Icons.add));
    await tester.tapAt(center.translate(0, -22));
    await tester.tapAt(center.translate(0, 22));
    expect(added, 2);
  });
}
