import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';

/// Contenido que entra al cambiar de pestaña (Documentos, Ofertas, gráfico).
void main() {
  Future<void> pump(WidgetTester tester, int index, {bool still = false}) =>
      tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TabShift(index: index, child: Text('modo $index')),
          ),
        ),
      );

  testWidgets('entra desde el lado de la pestaña nueva y acaba quieto', (
    tester,
  ) async {
    await pump(tester, 0);
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'al abrir no se mueve',
    );
    final home = tester.getTopLeft(find.text('modo 0')).dx;

    await pump(tester, 1);
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(find.text('modo 1')).dx, greaterThan(home));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('modo 1')).dx, home);

    await pump(tester, 0);
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(find.text('modo 0')).dx, lessThan(home));
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
  });

  testWidgets('con «quitar animaciones» cambia al momento', (tester) async {
    await pump(tester, 0, still: true);
    await pump(tester, 1, still: true);
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
  });
}
