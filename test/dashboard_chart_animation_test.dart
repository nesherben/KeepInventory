import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/features/dashboard/presentation/widgets/dashboard_chart.dart';
import 'package:keepinventory/features/sales/domain/payment_method.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// DASH: las barras crecen al abrir y al filtrar; las cifras del detalle
// cuentan hasta su valor; sin animaciones del sistema todo sale al momento
void main() {
  setUp(() => AppPreferences.privacyModeEnabled.value = false);

  Widget app({bool reduceMotion = false}) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: child!,
    ),
    home: const FullScreenChartScreen(
      dailySales: {'2026-10-02': 10, 'Feria': 80},
      dailyNetProfits: {'2026-10-02': 4, 'Feria': 30},
      revenueByMethodPerGroup: {
        'Feria': {PaymentMethod.cash: 80},
      },
    ),
  );

  int shown(String text) => find.text(text).evaluate().length;

  testWidgets('crece y cuenta hasta el valor final', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final midway = shown('80,00 €');
    await tester.pumpAndSettle();
    // Ingresos del detalle e importe en efectivo llegan a 80 al terminar
    expect(shown('80,00 €'), greaterThan(midway));
    expect(tester.takeException(), isNull);

    // Cambiar de filtro vuelve a hacer crecer las barras sin errores
    await tester.tap(
      find.text(
        (await AppLocalizations.delegate.load(const Locale('es'))).chartFairs,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('deslizar cambia de filtro, sin pasar de los extremos', (
    tester,
  ) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pumpAndSettle();
    String filter() => tester
        .widget<SegmentedButton<Object?>>(
          find.byWidgetPredicate((w) => w is SegmentedButton),
        )
        .selected
        .single
        .toString()
        .split('.')
        .last;
    Future<void> swipe(double dx) async {
      await tester.dragFrom(const Offset(400, 120), Offset(dx, 0));
      await tester.pumpAndSettle();
    }

    await swipe(200);
    expect(filter(), 'all');
    await swipe(-200);
    expect(filter(), 'fairs');
    await swipe(-200);
    await swipe(-200);
    expect(filter(), 'days');
    await swipe(200);
    expect(filter(), 'fairs');
    expect(tester.takeException(), isNull);
  });

  testWidgets('con muchas barras, deslizar sobre ellas no cambia el filtro', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FullScreenChartScreen(
          dailySales: {for (var i = 1; i <= 30; i++) 'Feria $i': 10},
          dailyNetProfits: {for (var i = 1; i <= 30; i++) 'Feria $i': 4},
          revenueByMethodPerGroup: const {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bars = find.byWidgetPredicate(
      (w) => w is ListView && w.scrollDirection == Axis.horizontal,
    );
    final scroll = tester.widget<ListView>(bars).controller!;
    final before = scroll.offset;

    await tester.drag(bars, const Offset(200, 0));
    await tester.pumpAndSettle();

    expect(scroll.offset, lessThan(before));
    final filter = tester.widget(
      find.byWidgetPredicate((w) => w is SegmentedButton),
    ) as SegmentedButton;
    expect(filter.selected.single.toString(), endsWith('all'));
  });

  testWidgets('sin animaciones del sistema sale al momento', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pump();
    final first = shown('80,00 €');
    await tester.pumpAndSettle();
    expect(shown('80,00 €'), first);
  });

  // Informe de Play: un importe infinito en un grupo rompía la escala
  // («Infinity or NaN toInt» en _niceTicks). Ahora cuenta como 0.
  testWidgets('un importe infinito o NaN no rompe la gráfica', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FullScreenChartScreen(
          dailySales: {'2026-10-02': double.infinity, 'Feria': 80},
          dailyNetProfits: {'2026-10-02': double.nan, 'Feria': 30},
          revenueByMethodPerGroup: {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
