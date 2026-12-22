import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/sales/presentation/widgets/archived_tickets_toggle.dart';

void main() {
  Widget host({required bool selected, int count = 2, bool still = false}) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Scaffold(
            body: ArchivedTicketsToggle(
              count: count,
              selected: selected,
              tooltip: 'Mostrar ocultos',
              onPressed: () {},
            ),
          ),
        ),
      );

  testWidgets('the box opens, can be reversed halfway and comes to rest', (
    tester,
  ) async {
    await tester.pumpWidget(host(selected: false));
    await tester.pumpWidget(host(selected: true));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpWidget(host(selected: false));
    await tester.pumpAndSettle();
    // Nada se mueve en reposo
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('hiding a ticket updates the number and finishes', (
    tester,
  ) async {
    await tester.pumpWidget(host(selected: false));
    await tester.pumpWidget(host(selected: false, count: 3));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('with animations off nothing moves', (tester) async {
    await tester.pumpWidget(host(selected: false, still: true));
    await tester.pumpWidget(host(selected: true, count: 3, still: true));
    CustomPainter box() => tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.size == const Size.square(24),
            ),
          ),
        )
        .painter!;
    // La caja ya está abierta del todo en el primer fotograma (el botón de
    // Material sí funde su color)
    final first = box();
    await tester.pumpAndSettle();
    expect(box().shouldRepaint(first), isFalse);
  });
}
