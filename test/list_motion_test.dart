import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/list_motion.dart';

// CORE-023: listas con entrada en cascada, elemento nuevo fundido y salida
// al borrar
void main() {
  Widget list(ListMotion motion, List<int> ids, {bool reduce = false}) =>
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              motion.sync(ids);
              return ListView.builder(
                itemCount: ids.length,
                itemExtent: 60,
                itemBuilder: (context, i) => motion.item(
                  id: ids[i],
                  index: i,
                  child: Text('Elemento ${ids[i]}'),
                ),
              );
            },
          ),
        ),
      );

  double opacityOf(WidgetTester tester, String text) => tester
      .widget<Opacity>(
        find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
      )
      .opacity;

  testWidgets('al abrir entran en cascada', (tester) async {
    final motion = ListMotion();
    await tester.pumpWidget(list(motion, [1, 2, 3]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // El primero va por delante del tercero
    expect(
      opacityOf(tester, 'Elemento 1'),
      greaterThan(opacityOf(tester, 'Elemento 3')),
    );
    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Elemento 3'), 1);
  });

  testWidgets('un elemento nuevo aparece fundido, los demás quietos', (
    tester,
  ) async {
    final motion = ListMotion();
    await tester.pumpWidget(list(motion, [1, 2]));
    await tester.pumpAndSettle();
    await tester.pumpWidget(list(motion, [1, 2, 3]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacityOf(tester, 'Elemento 3'), lessThan(1));
    expect(opacityOf(tester, 'Elemento 1'), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('al borrar sale y se pliega antes de quitarlo', (tester) async {
    final motion = ListMotion();
    await tester.pumpWidget(list(motion, [1, 2]));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.text('Elemento 1'));
    var done = false;
    motion.leave(ctx, [1]).then((_) => done = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(opacityOf(tester, 'Elemento 1'), lessThan(1));
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(done, isTrue);
    await tester.pumpWidget(list(motion, [2]));
    await tester.pumpAndSettle();
    expect(find.text('Elemento 1'), findsNothing);
    expect(motion.leaving, isEmpty);
  });

  testWidgets('sin animaciones del sistema no espera al borrar', (
    tester,
  ) async {
    final motion = ListMotion();
    await tester.pumpWidget(list(motion, [1], reduce: true));
    await tester.pump();
    expect(opacityOf(tester, 'Elemento 1'), 1);
    final ctx = tester.element(find.text('Elemento 1'));
    var done = false;
    motion.leave(ctx, [1]).then((_) => done = true);
    await tester.pump();
    expect(done, isTrue);
  });
}
