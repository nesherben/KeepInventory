import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';

// CORE-037: la cifra entera manda; solo se abrevia si se cortaría
void main() {
  const full = '1.001.000,00 €';
  const short = '1,001 mill €';

  Future<void> pump(WidgetTester tester, double width) => tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: SizedBox(
          width: width,
          child: const FitAmount(
            full,
            short: short,
            style: TextStyle(fontSize: 10, letterSpacing: 0),
          ),
        ),
      ),
    ),
  );

  testWidgets('con sitio se ve entera', (tester) async {
    await pump(tester, 300);
    expect(find.text(full), findsOneWidget);
    expect(find.text(short), findsNothing);
  });

  testWidgets('sin sitio se abrevia', (tester) async {
    await pump(tester, 130);
    expect(find.text(short), findsOneWidget);
    expect(find.text(full), findsNothing);
  });
}
