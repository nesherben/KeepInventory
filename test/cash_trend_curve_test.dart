import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/dashboard/presentation/widgets/cash_trend_curve.dart';

void main() {
  for (final values in <List<double>>[
    [99, 109, 129, 154, 184, 224],
    [0, 12],
    [50, 50, 50],
    [40, 30, 35],
  ]) {
    testWidgets('dibuja sin fallar con $values', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: CashTrendCurve(values: values)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CashTrendCurve)), const Size(112, 40));
    });
  }
}
