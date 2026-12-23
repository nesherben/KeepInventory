import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/features/dashboard/domain/dashboard_today_summary.dart';
import 'package:keepinventory/core/theme/app_colors.dart';
import 'package:keepinventory/features/dashboard/presentation/widgets/dashboard_summary_grid.dart';
import 'package:keepinventory/features/dashboard/presentation/widgets/method_mini_bars.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// DASH-008 «Importes muy grandes»: la cifra se ve siempre entera
void main() {
  Future<void> pump(
    WidgetTester tester, {
    required double width,
    required double cost,
    double textScale = 1,
    double revenue = 0,
    double lost = 0,
    double profit = 5,
    bool hide = false,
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
                  netProfit: profit,
                  totalRevenue: revenue,
                  offersLost: lost,
                  hideAmounts: hide,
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

  // DASH-009: lo dejado de ganar con ofertas, en la ficha del beneficio
  group('ficha del beneficio', () {
    Future<AppLocalizations> open(
      WidgetTester tester, {
      required double lost,
      bool hide = false,
    }) async {
      final l = await AppLocalizations.delegate.load(const Locale('es'));
      await pump(
        tester,
        width: 411,
        cost: 5,
        revenue: 100,
        profit: 60,
        lost: lost,
        hide: hide,
      );
      await tester.tap(find.text(l.dashNetProfit));
      await tester.pumpAndSettle();
      return l;
    }

    testWidgets('con ofertas: tramo amarillo y fila, sin tocar lo demás', (
      tester,
    ) async {
      final l = await open(tester, lost: 10);
      expect(find.text(l.offersLostLabel), findsOneWidget);
      expect(find.text('10,00 €'), findsOneWidget);
      expect(find.text('40,00 €'), findsOneWidget);
      expect(find.text('100,00 €'), findsOneWidget);
      final bar = tester.widget<MethodMiniBars>(find.byType(MethodMiniBars));
      expect(bar.values.map((v) => v.$2), [40, 60, 10]);
      expect(bar.values.last.$1, AppColors.accent);
    });

    testWidgets('sin ofertas no sale nada', (tester) async {
      final l = await open(tester, lost: 0);
      expect(find.text(l.offersLostLabel), findsNothing);
      expect(
        tester.widget<MethodMiniBars>(find.byType(MethodMiniBars)).values,
        hasLength(2),
      );
    });

    testWidgets('con privacidad se oculta el importe', (tester) async {
      final l = await open(tester, lost: 10, hide: true);
      expect(find.text(l.offersLostLabel), findsOneWidget);
      expect(find.text('10,00 €'), findsNothing);
    });
  });

  testWidgets('72,55 mil € con la letra al 130 %', (tester) async {
    await pump(tester, width: 411, cost: 72552.5, textScale: 1.3);
    expectWhole(tester, '72,55 mil €');
  });

  testWidgets('1,11 mill € en un móvil de 360 dp', (tester) async {
    await pump(tester, width: 360, cost: 1111110);
    expectWhole(tester, '1,11 mill €');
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
