import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/adaptive_card_list.dart';
import 'package:keepinventory/features/inventory/presentation/widgets/inventory_product_widgets.dart';

void main() {
  testWidgets('inventario: con letra grande la tarjeta pide más ancho', (
    tester,
  ) async {
    late double width;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: _AndroidScaler()),
        child: Builder(
          builder: (context) {
            width = InventoryProductCard.minWidthOf(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(width, closeTo(390, 0.01));
  });

  // INV-009: el relleno de la lista es de 32 px
  test('inventario: dos columnas solo con sitio para dos tarjetas', () {
    int columns(double screen) => AdaptiveCardList.columnsFor(
      screen - 32,
      minColumnWidth: InventoryProductCard.minWidth,
      gap: 8,
      maxColumns: 2,
    );
    expect([360, 411, 480, 600].map((w) => columns(w.toDouble())), [
      1,
      1,
      1,
      1,
    ]);
    expect([640, 690, 699].map((w) => columns(w.toDouble())), [2, 2, 2]);
  });

  test('columns grow with the available width', () {
    expect(AdaptiveCardList.columnsFor(360), 1);
    expect(AdaptiveCardList.columnsFor(800), 1);
    expect(AdaptiveCardList.columnsFor(900), 2);
    expect(AdaptiveCardList.columnsFor(1300), 3);
    expect(AdaptiveCardList.columnsFor(4000), 3);
  });

  testWidgets('wide: lays cards in several columns; narrow: one column', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Widget app(double width) => MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            height: 800,
            child: AdaptiveCardList(
              itemCount: 5,
              itemBuilder: (_, i) => SizedBox(height: 50, child: Text('c$i')),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(app(1100));
    // Dos columnas: c0 y c1 en la misma fila, c4 solo en la última
    expect(
      tester.getTopLeft(find.text('c0')).dy,
      tester.getTopLeft(find.text('c1')).dy,
    );
    expect(find.text('c4'), findsOneWidget);

    await tester.pumpWidget(app(400));
    expect(
      tester.getTopLeft(find.text('c1')).dy,
      greaterThan(tester.getTopLeft(find.text('c0')).dy),
    );
  });
}

/// Como Android 14+: agranda el texto normal y casi nada los tamaños altos.
class _AndroidScaler extends TextScaler {
  const _AndroidScaler();

  @override
  double scale(double fontSize) => fontSize < 30 ? fontSize * 1.3 : fontSize;

  @override
  double get textScaleFactor => 1.3;
}
