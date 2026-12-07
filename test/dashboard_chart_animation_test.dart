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

  testWidgets('sin animaciones del sistema sale al momento', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pump();
    final first = shown('80,00 €');
    await tester.pumpAndSettle();
    expect(shown('80,00 €'), first);
  });
}
