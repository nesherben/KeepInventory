import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_alerts.dart';

// CORE-020: los avisos bajan desde arriba con una barra del tiempo que les
// queda; se van solos, al tocarlos o al deslizarlos hacia arriba, y
// mantener el dedo encima pausa el tiempo
void main() {
  late BuildContext ctx;

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );

  double barWidth(WidgetTester tester) => tester
      .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
      .widthFactor!;

  testWidgets('se va solo cuando la barra se vacía', (tester) async {
    await pump(tester);
    AppAlerts.showInfo(ctx, 'Guardado', duration: const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Guardado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    final half = barWidth(tester);
    expect(half, inInclusiveRange(0.3, 0.7));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Guardado'), findsNothing);
  });

  testWidgets('mantener el dedo pausa la barra', (tester) async {
    await pump(tester);
    AppAlerts.showInfo(ctx, 'Pausa', duration: const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Pausa')),
    );
    await tester.pump(const Duration(milliseconds: 50));
    final held = barWidth(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(barWidth(tester), held);
    expect(find.text('Pausa'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Pausa'), findsNothing);
  });

  testWidgets('al tocarlo se cierra y pasa al siguiente', (tester) async {
    await pump(tester);
    AppAlerts.showSuccess(ctx, 'Primero');
    AppAlerts.showError(ctx, 'Segundo');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Primero'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Primero'), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Segundo'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('deslizar hacia arriba lo quita', (tester) async {
    await pump(tester);
    AppAlerts.showInfo(ctx, 'Fuera');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.fling(find.text('Fuera'), const Offset(0, -300), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Fuera'), findsNothing);
  });
}
