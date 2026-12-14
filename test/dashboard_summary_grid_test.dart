import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/features/dashboard/domain/dashboard_today_summary.dart';
import 'package:keepinventory/features/dashboard/presentation/widgets/dashboard_summary_grid.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// DASH-008 «Importes muy grandes»: la cifra se ve siempre entera
void main() {
  Future<void> pump(
    WidgetTester tester, {
    required double width,
    required double cost,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 900),
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DashboardSummaryGrid(
                  today: DashboardTodaySummary.from(
                    const [],
                    const [],
                    DateTime(2026, 12, 13),
                  ),
                  inventoryCost: cost,
                  expectedRevenue: 5,
                  netProfit: 5,
                  onOpenTickets: () {},
                  onOpenInventory: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// El texto pintado (con su reducción) cabe en su tarjeta y en una línea.
  void expectWhole(WidgetTester tester, String amount) {
    final finder = find.text(amount);
    expect(finder, findsOneWidget);
    final card = tester.getRect(
      find.ancestor(of: finder, matching: find.byType(AppCard)),
    );
    final box = tester.renderObject<RenderBox>(
      find.descendant(of: finder, matching: find.byType(RichText)),
    );
    // Ancho real del texto, no el de su hueco
    final natural = box.getMaxIntrinsicWidth(double.infinity);
    expect(natural, lessThanOrEqualTo(box.size.width + 0.01));
    expect(box.size.height, lessThan(box.getMinIntrinsicHeight(9999) + 1));
    final right = box.localToGlobal(Offset(natural, 0)).dx;
    expect(right, lessThanOrEqualTo(card.right - 12 + 0.5));
  }

  testWidgets('72,55 mil € con la letra al 130 %', (tester) async {
    await pump(tester, width: 411, cost: 72552.5, textScale: 1.3);
    expectWhole(tester, '72,55 mil €');
  });

  testWidgets('1,111 mill € en un móvil de 360 dp', (tester) async {
    await pump(tester, width: 360, cost: 1111110);
    expectWhole(tester, '1,111 mill €');
  });

  testWidgets('un importe corto sigue a 17 px, sin reducir', (tester) async {
    await pump(tester, width: 411, cost: 4);
    expectWhole(tester, '4,00 €');
    final finder = find.text('4,00 €');
    expect(tester.widget<Text>(finder).style!.fontSize, 17);
    final box = tester.renderObject<RenderBox>(finder);
    final scale =
        box.localToGlobal(const Offset(10, 0)).dx -
        box.localToGlobal(Offset.zero).dx;
    expect(scale, closeTo(10, 0.001));
  });
}
