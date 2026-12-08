import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/sales/presentation/shown_tab_listener.dart';

void main() {
  testWidgets('avisa al pasar la mitad, sin soltar el dedo', (tester) async {
    final controller = TabController(length: 2, vsync: const TestVSync());
    addTearDown(controller.dispose);
    final shown = <int>[];
    listenShownTab(controller, shown.add);
    await tester.pumpWidget(
      MaterialApp(
        home: TabBarView(
          controller: controller,
          children: const [Text('Productos'), Text('Packs')],
        ),
      ),
    );

    final gesture = await tester.startGesture(const Offset(700, 300));
    await gesture.moveBy(const Offset(-200, 0));
    await tester.pump();
    expect(shown, isEmpty);

    await gesture.moveBy(const Offset(-300, 0));
    await tester.pump();
    expect(shown, [1]);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(shown, [1]);
  });
}
