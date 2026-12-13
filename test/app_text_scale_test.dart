import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_text_scale.dart';

// CORE-030: tope del tamaño de letra
void main() {
  for (final (system, expected) in [(0.85, 8.5), (1.15, 11.5), (2.0, 13.0)]) {
    testWidgets('letra x$system, también en diálogos', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = system;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final scaled = <double>[];
      Widget probe() => Builder(
        builder: (context) {
          scaled.add(MediaQuery.textScalerOf(context).scale(10));
          return const SizedBox();
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => AppTextScale(child: child!),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showDialog<void>(context: context, builder: (_) => probe()),
              child: probe(),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TextButton), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(scaled.length, greaterThanOrEqualTo(2));
      expect(scaled, everyElement(closeTo(expected, 0.01)));
    });
  }
}
