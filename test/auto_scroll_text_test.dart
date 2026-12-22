import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/auto_scroll_text.dart';

// SALES-022: un nombre largo se desplaza en bucle
void main() {
  const long = 'Camiseta de algodón ecológico con un nombre larguísimo';

  Future<void> pump(WidgetTester tester, String text, {bool reduce = false}) =>
      tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Center(
              child: SizedBox(width: 120, child: AutoScrollText(text)),
            ),
          ),
        ),
      );

  Finder moving() => find.byType(SingleChildScrollView);
  double offset(WidgetTester tester) =>
      tester.widget<SingleChildScrollView>(moving()).controller!.offset;

  testWidgets('se desplaza, vuelve al principio y repite', (tester) async {
    await pump(tester, long);
    for (var pass = 0; pass < 3; pass++) {
      expect(offset(tester), 0);
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pump(const Duration(milliseconds: 500));
      expect(offset(tester), greaterThan(0), reason: 'pasada $pass');
      await tester.pumpAndSettle();
      final position = tester
          .widget<SingleChildScrollView>(moving())
          .controller!
          .position;
      expect(position.pixels, position.maxScrollExtent);
      await tester.pump(const Duration(milliseconds: 1100));
    }
  });

  testWidgets('otro nombre en el mismo hueco empieza desde el principio', (
    tester,
  ) async {
    await pump(tester, long);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 500));
    await pump(tester, '$long 2');
    expect(offset(tester), 0);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(offset(tester), greaterThan(0));
  });

  testWidgets('un nombre que cabe no se mueve', (tester) async {
    await pump(tester, 'Taza');
    await tester.pump(const Duration(seconds: 3));
    expect(offset(tester), 0);
  });

  testWidgets('con animaciones reducidas no se mueve', (tester) async {
    await pump(tester, long, reduce: true);
    await tester.pump(const Duration(seconds: 3));
    expect(moving(), findsNothing);
    expect(find.text(long), findsOneWidget);
  });
}
