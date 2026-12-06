import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';

// SALES-018 / CORE-023: check de venta y marco de selección
void main() {
  testWidgets('el check no bloquea toques y se va en menos de 1 s', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  taps++;
                  SuccessBurst.show(context);
                },
                child: const Text('Cobrar'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Cobrar'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    // El botón de debajo sigue respondiendo con el check a la vista
    await tester.tap(find.text('Cobrar'), warnIfMissed: false);
    expect(taps, 2);
    // Avanza el reloj en pasos (los temporizadores se procesan entre frames)
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  group('SelectionGlow', () {
    Future<void> pump(
      WidgetTester tester,
      bool selected, {
      bool reduce = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: SelectionGlow(
            selected: selected,
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      ),
    );

    testWidgets('pulsa al seleccionar y luego se queda quieto', (tester) async {
      await pump(tester, false);
      await pump(tester, true);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('sin pulso con animaciones reducidas', (tester) async {
      await pump(tester, false, reduce: true);
      await pump(tester, true, reduce: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
