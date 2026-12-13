import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';

// CORE-023 / SALES-019: números que ruedan, botones con peso y bote
void main() {
  Widget app(Widget child, {bool reduce = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  group('RollingNumber', () {
    testWidgets('al subir, el nuevo entra desde abajo', (tester) async {
      await tester.pumpWidget(app(const RollingNumber(text: '1', value: 1)));
      await tester.pumpWidget(app(const RollingNumber(text: '2', value: 2)));
      await tester.pump(const Duration(milliseconds: 60));
      final y2 = tester.getCenter(find.text('2')).dy;
      final y1 = tester.getCenter(find.text('1')).dy;
      expect(y2, greaterThan(y1));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsNothing);
    });

    testWidgets('al bajar, el nuevo entra desde arriba', (tester) async {
      await tester.pumpWidget(app(const RollingNumber(text: '5', value: 5)));
      await tester.pumpWidget(app(const RollingNumber(text: '4', value: 4)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(
        tester.getCenter(find.text('4')).dy,
        lessThan(tester.getCenter(find.text('5')).dy),
      );
    });

    testWidgets('sin animaciones: cambia directamente', (tester) async {
      await tester.pumpWidget(
        app(const RollingNumber(text: '1', value: 1), reduce: true),
      );
      await tester.pumpWidget(
        app(const RollingNumber(text: '2', value: 2), reduce: true),
      );
      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsOneWidget);
    });
  });

  testWidgets('PressScale se hunde con el dedo y vuelve a su tamaño', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const PressScale(
          child: ColoredBox(
            color: Colors.red,
            child: SizedBox(key: Key('press'), width: 100, height: 100),
          ),
        ),
      ),
    );
    final box = find.byKey(const Key('press'));
    final gesture = await tester.startGesture(tester.getCenter(box));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getRect(box).width, lessThan(99));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getRect(box).width, closeTo(100, 0.5));
  });

  testWidgets('PressScale: soltar cuando ya no está en pantalla no falla', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const PressScale(
          child: ColoredBox(
            color: Colors.red,
            child: SizedBox.square(dimension: 100),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Scaffold)),
    );
    await tester.pumpWidget(app(const SizedBox()));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('BounceOnChange bota al cambiar el disparador', (tester) async {
    Widget w(int t) => app(
      BounceOnChange(trigger: t, child: const SizedBox(width: 50, height: 50)),
    );
    await tester.pumpWidget(w(0));
    await tester.pumpWidget(w(1));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.getRect(find.byType(SizedBox).last).width, greaterThan(55));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(SizedBox).last).width, closeTo(50, 0.5));
  });
}
