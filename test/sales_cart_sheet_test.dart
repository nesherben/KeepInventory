import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/sales/presentation/widgets/sales_cart_sheet.dart';
import 'package:keepinventory/features/sales/presentation/widgets/sales_cart_total_summary.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// SALES-027: el carrito del móvil se abre tocando su cabecera
void main() {
  late DraggableScrollableController controller;
  late AppLocalizations l;
  const min = 0.12;
  var charged = 0;
  setUp(() => charged = 0);

  setUpAll(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });

  Future<void> pump(
    WidgetTester tester, {
    int items = 2,
    double total = 25,
    double width = 411,
    double textScale = 1,
    bool still = false,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    controller = DraggableScrollableController();
    addTearDown(controller.dispose);
    final bounce = ValueNotifier(0);
    addTearDown(bounce.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: still,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: SalesCartSheet(
            controller: controller,
            minSize: min,
            bodyHeight: 900,
            itemCountLabel: '$items',
            itemCount: items,
            itemCountBounce: bounce,
            hasExtraLine: false,
            hasItems: items > 0,
            totalSummary: SalesCartTotalSummary(
              baseTotal: total,
              total: total,
              itemCount: items,
              fontSize: 22,
              hasAdjustment: false,
              onTotalAdjusted: (_) {},
              onReset: () {},
            ),
            cartItems: const Text('líneas'),
            paymentMethodSelector: const Text('métodos'),
            checkoutButton: FilledButton(
              onPressed: () => charged++,
              child: const Text('cobrar de verdad'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tocar la cabecera abre y otra vez pliega', (tester) async {
    await pump(tester);
    expect(find.text('métodos'), findsNothing);
    await tester.tapAt(const Offset(45, 900 - 60)); // El icono del carrito
    await tester.pumpAndSettle();
    expect(controller.size, closeTo(0.7, 0.001));
    expect(find.text('métodos'), findsOneWidget);

    await tester.tapAt(const Offset(200, 900 * 0.3 + 12)); // El tirador
    await tester.pumpAndSettle();
    expect(controller.size, closeTo(min, 0.001));
  });

  testWidgets('un doble toque en la barra no registra la venta', (
    tester,
  ) async {
    await pump(tester);
    const at = Offset(250, 900 - 45);
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.pumpAndSettle();
    expect(find.text('cobrar de verdad'), findsOneWidget);
    expect(charged, 0);
    // Pasado un instante, cobra normal
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.text('cobrar de verdad'));
    expect(charged, 1);
  });

  testWidgets('sigue abriéndose al arrastrar, también desde el total', (
    tester,
  ) async {
    await pump(tester);
    final total = tester.getCenter(find.byType(SalesCartTotalSummary));
    await tester.dragFrom(total - const Offset(40, 0), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(controller.size, greaterThan(0.5));
  });

  bool atRest() =>
      (controller.size - min).abs() < 0.001 ||
      (controller.size - 0.7).abs() < 0.001;

  testWidgets('soltado a medias acaba abierto o plegado', (tester) async {
    for (final distance in [15.0, 40.0, 120.0, 260.0, 400.0]) {
      await pump(tester);
      final drag = await tester.startGesture(const Offset(45, 900 - 60));
      for (var i = 0; i < 10; i++) {
        await drag.moveBy(Offset(0, -distance / 10));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pump(const Duration(milliseconds: 300));
      await drag.up();
      await tester.pumpAndSettle();
      expect(atRest(), isTrue, reason: '$distance → ${controller.size}');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('tocarlo mientras se mueve no lo deja a medias', (tester) async {
    for (final wait in [40, 90, 150, 220]) {
      await pump(tester);
      await tester.tapAt(const Offset(250, 900 - 45));
      await tester.pump();
      await tester.pump(Duration(milliseconds: wait));
      await tester.tapAt(const Offset(250, 900 - 45));
      await tester.pumpAndSettle();
      expect(atRest(), isTrue, reason: '$wait ms → ${controller.size}');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a medio abrir, la barra con el total queda por delante', (
    tester,
  ) async {
    await pump(tester);
    controller.jumpTo(min + 0.03);
    await tester.pump();
    final total = tester.getCenter(
      find.textContaining('25', findRichText: true).first,
    );
    // Lo primero que recibe el toque ahí no es el pie de cobro
    final path = tester.hitTestOnBinding(total).path.map((e) => e.target);
    final header = tester.renderObject(
      find
          .ancestor(
            of: find.byType(SalesCartTotalSummary),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    final pay = tester.renderObject(find.text('métodos'));
    expect(path, contains(header));
    final targets = path.toList();
    expect(
      targets.contains(pay) && targets.indexOf(pay) < targets.indexOf(header),
      isFalse,
    );
    // Y se pinta después (encima)
    final stack = tester.widget<Stack>(
      find
          .ancestor(of: find.byType(ListView), matching: find.byType(Stack))
          .first,
    );
    expect(
      find.descendant(
        of: find.byWidget(stack.children.last),
        matching: find.byType(SalesCartTotalSummary),
      ),
      findsOneWidget,
    );
  });

  testWidgets('el menú del total no abre el carrito', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip(l.salesAdjustTotal));
    await tester.pumpAndSettle();
    expect(controller.size, closeTo(min, 0.001));
  });

  testWidgets('en 360 dp, letra al 130 % y total largo no se corta nada', (
    tester,
  ) async {
    await pump(tester, width: 360, textScale: 1.3, total: 12345.67);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byTooltip(l.salesAdjustTotal)).width, 40);
    expect(
      tester.getRect(find.byType(SalesCartTotalSummary)).left,
      greaterThanOrEqualTo(66),
    );
  });

  testWidgets('sin animaciones se abre al momento', (tester) async {
    await pump(tester, still: true);
    await tester.tapAt(const Offset(45, 900 - 60));
    await tester.pump();
    expect(controller.size, closeTo(0.7, 0.001));
  });
}
