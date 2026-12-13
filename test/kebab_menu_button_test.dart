import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/kebab_menu_button.dart';

// CORE-028: los tres puntos se convierten en los iconos del menú
void main() {
  late List<String> done;
  setUp(() => done = []);

  Widget app({
    int count = 2,
    bool show = true,
    bool reduce = false,
    bool enabled = true,
    Alignment alignment = Alignment.center,
  }) => MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
      child: child!,
    ),
    home: Scaffold(
      body: Align(
        alignment: alignment,
        child: show
            ? KebabMenuButton(
                enabled: enabled,
                actions: [
                  for (var i = 0; i < count; i++)
                    KebabAction(
                      icon: i.isEven ? Icons.edit : Icons.delete,
                      label: 'op$i',
                      destructive: i == 1,
                      onTap: () => done.add('op$i'),
                    ),
                ],
              )
            : const SizedBox(),
      ),
    ),
  );

  double opacityOf(WidgetTester tester, Finder icon) => tester
      .widget<Opacity>(
        find.ancestor(of: icon, matching: find.byType(Opacity)).first,
      )
      .opacity;
  final kebab = find.byIcon(Icons.more_vert);
  final layer = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_DotsPainter',
  );

  for (final count in [1, 2, 3, 5]) {
    testWidgets('$count opciones: abre, aterriza y vuelve', (tester) async {
      await tester.pumpWidget(app(count: count));
      await tester.tap(kebab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(layer, findsOneWidget);
      // Que se pinten de verdad, no solo que exista la capa
      expect(
        layer,
        paints
          ..circle()
          ..circle()
          ..circle(),
      );
      expect(opacityOf(tester, kebab), 0);
      expect(opacityOf(tester, find.byIcon(Icons.edit).first), 0);
      await tester.pumpAndSettle();
      expect(layer, findsNothing);
      expect(opacityOf(tester, find.byIcon(Icons.edit).first), 1);

      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(layer, findsOneWidget);
      expect(layer, paints..circle());
      await tester.pumpAndSettle();
      expect(layer, findsNothing);
      expect(opacityOf(tester, kebab), 1);
      expect(find.text('op0'), findsNothing);
      expect(done, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('elegir a media animación actúa una sola vez', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(kebab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.text('op0'));
    await tester.pumpAndSettle();
    expect(done, ['op0']);
    expect(layer, findsNothing);
    expect(opacityOf(tester, kebab), 1);
  });

  for (final ms in [100, 600]) {
    testWidgets('quitar el botón con el menú abierto ($ms ms)', (tester) async {
      await tester.pumpWidget(app());
      await tester.tap(kebab);
      await tester.pump();
      await tester.pump(Duration(milliseconds: ms));
      await tester.pumpWidget(app(show: false));
      await tester.pumpAndSettle();
      expect(layer, findsNothing);
      expect(opacityOf(tester, find.byIcon(Icons.edit)), 1);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('en la esquina inferior el menú cabe entero', (tester) async {
    await tester.pumpWidget(app(alignment: Alignment.bottomRight, count: 3));
    await tester.tap(kebab);
    await tester.pumpAndSettle();
    final screen = Offset.zero & tester.view.physicalSize / 3;
    for (var i = 0; i < 3; i++) {
      final r = tester.getRect(find.text('op$i'));
      expect(screen.contains(r.topLeft), isTrue);
      expect(screen.contains(r.bottomRight), isTrue);
    }
  });

  testWidgets('sin animaciones: sin puntos en vuelo', (tester) async {
    await tester.pumpWidget(app(reduce: true));
    await tester.tap(kebab);
    await tester.pump();
    await tester.pump();
    expect(layer, findsNothing);
    expect(opacityOf(tester, find.byIcon(Icons.edit)), 1);
    await tester.tap(find.text('op1'));
    await tester.pumpAndSettle();
    expect(done, ['op1']);
  });

  testWidgets('TalkBack: botón y opciones se anuncian', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app());
    expect(find.byTooltip('Show menu'), findsOneWidget);
    await tester.tap(kebab);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('op0'), findsOneWidget);
    expect(find.bySemanticsLabel('op1'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('desactivado no abre', (tester) async {
    await tester.pumpWidget(app(enabled: false));
    await tester.tap(kebab);
    await tester.pumpAndSettle();
    expect(find.text('op0'), findsNothing);
  });
}
