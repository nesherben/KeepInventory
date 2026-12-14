import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/auto_scroll_text.dart';

// SALES-022: un nombre largo se desplaza una vez y se queda quieto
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

  testWidgets('una pasada, quieto con «…» y otra si cambia', (tester) async {
    await pump(tester, long);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(offset(tester), greaterThan(0));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(moving(), findsNothing);
    expect(
      tester.widget<Text>(find.text(long)).overflow,
      TextOverflow.ellipsis,
    );

    await pump(tester, '$long 2');
    expect(moving(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(moving(), findsNothing);
  });

  testWidgets('con animaciones reducidas no se mueve', (tester) async {
    await pump(tester, long, reduce: true);
    await tester.pump(const Duration(seconds: 3));
    expect(moving(), findsNothing);
    expect(find.text(long), findsOneWidget);
  });
}
