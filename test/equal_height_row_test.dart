import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/equal_height_row.dart';

void main() {
  testWidgets(
    'las columnas acaban a la misma altura, con LayoutBuilder dentro',
    (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 400,
              child: EqualHeightRow(
                gap: 20,
                children: [
                  StretchColumn(
                    grow: 0,
                    children: [
                      Container(key: const Key('grow'), height: 50),
                      const SizedBox(key: Key('last'), height: 30),
                    ],
                  ),
                  LayoutBuilder(
                    builder: (context, box) =>
                        const SizedBox(key: Key('tall'), height: 200),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final row = tester.getSize(find.byType(EqualHeightRow));
      expect(row, const Size(400, 200));
      // La izquierda crece: el bloque que crece ocupa el hueco y el último
      // acaba abajo
      expect(tester.getSize(find.byKey(const Key('grow'))).height, 170);
      expect(tester.getBottomLeft(find.byKey(const Key('last'))).dy, 200);
      expect(tester.getTopLeft(find.byKey(const Key('tall'))).dx, 210);
      expect(tester.getSize(find.byKey(const Key('tall'))).width, 190);
    },
  );

  testWidgets('sin grow, el hueco se reparte y el último acaba abajo', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: EqualHeightRow(
              children: [
                const StretchColumn(
                  children: [
                    SizedBox(key: Key('a'), height: 20),
                    SizedBox(key: Key('b'), height: 20),
                  ],
                ),
                Container(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.getTopLeft(find.byKey(const Key('a'))).dy, 0);
    expect(tester.getBottomLeft(find.byKey(const Key('b'))).dy, 120);
  });
}
