import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/drawer_swipe.dart';

void main() {
  final rowKey = GlobalKey();
  late ScrollController row;

  Future<void> pump(WidgetTester tester) async {
    row = ScrollController();
    final scaffoldKey = GlobalKey<ScaffoldState>();
    await tester.pumpWidget(
      MaterialApp(
        home: DrawerSwipe(
          scaffoldKey: scaffoldKey,
          child: Scaffold(
            key: scaffoldKey,
            drawer: const Drawer(child: Text('menú')),
            body: Column(
              children: [
                SizedBox(
                  key: rowKey,
                  height: 60,
                  child: ListView(
                    controller: row,
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (var i = 0; i < 30; i++)
                        SizedBox(width: 100, child: Text('filtro $i')),
                    ],
                  ),
                ),
                const Expanded(child: SizedBox.expand()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> swipeRight(WidgetTester tester, Offset from) async {
    final gesture = await tester.startGesture(from);
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('deslizar en una zona normal abre el menú', (tester) async {
    await pump(tester);
    await swipeRight(tester, const Offset(200, 400));
    expect(find.text('menú'), findsOneWidget);
  });

  testWidgets('deslizar una fila desplazada la mueve y no abre el menú', (
    tester,
  ) async {
    await pump(tester);
    row.jumpTo(800);
    await tester.pump();
    await swipeRight(tester, tester.getCenter(find.byKey(rowKey)));
    expect(find.text('menú'), findsNothing);
    expect(row.offset, lessThan(800));
  });

  testWidgets('con la fila al principio, el gesto abre el menú', (
    tester,
  ) async {
    await pump(tester);
    await swipeRight(tester, tester.getCenter(find.byKey(rowKey)));
    expect(find.text('menú'), findsOneWidget);
  });
}
