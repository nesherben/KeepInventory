import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/blinking_eye_icon.dart';

// Ojo del modo privacidad: quieto en cada estado; el párpado baja al cerrar,
// o se abre con un parpadeo rápido
void main() {
  Widget app(bool closed) => MaterialApp(
    home: Scaffold(
      body: Center(child: BlinkingEyeIcon(closed: closed)),
    ),
  );

  testWidgets('cerrar y abrir anima sin errores y mide 24', (tester) async {
    await tester.pumpWidget(app(false));
    expect(tester.getSize(find.byType(BlinkingEyeIcon)), const Size(24, 24));
    await tester.pumpWidget(app(true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(false));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('quieto en sus dos estados: no se anima solo', (tester) async {
    for (final closed in [false, true]) {
      await tester.pumpWidget(app(closed));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 20));
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
  });

  testWidgets('al cerrar, el párpado baja animado', (tester) async {
    await tester.pumpWidget(app(false));
    await tester.pumpWidget(app(true));
    // A mitad del gesto aún se mueve; al final, cerrado
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
