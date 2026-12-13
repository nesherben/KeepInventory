import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/kebab_menu_button.dart';
import 'package:keepinventory/features/sales/presentation/widgets/sales_cart_total_summary.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// CORE-028: menú ⋮ del total del carrito
void main() {
  late AppLocalizations l10n;
  late double? adjusted;
  late int resets;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });
  setUp(() {
    adjusted = null;
    resets = 0;
  });

  Widget app({int items = 2, bool adjustment = true}) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SalesCartTotalSummary(
          baseTotal: 20,
          total: 18,
          itemCount: items,
          fontSize: 20,
          hasAdjustment: adjustment,
          onTotalAdjusted: (v) => adjusted = v,
          onReset: () => resets++,
        ),
      ),
    ),
  );

  final kebab = find.byType(KebabMenuButton);

  testWidgets('ajustar el total guarda el importe acordado', (tester) async {
    await tester.pumpWidget(app(adjustment: false));
    expect(tester.getSize(kebab), const Size(40, 40));
    await tester.tap(kebab);
    await tester.pumpAndSettle();
    expect(find.text(l10n.salesResetTotalAdjustment), findsNothing);
    await tester.tap(find.text(l10n.salesAdjustTotal));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '15');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(adjusted, 15);
  });

  testWidgets('con ajuste se puede quitar', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(kebab);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.salesResetTotalAdjustment));
    await tester.pumpAndSettle();
    expect(resets, 1);
    expect(adjusted, isNull);
  });

  testWidgets('con el carrito vacío no se abre', (tester) async {
    await tester.pumpWidget(app(items: 0));
    await tester.tap(kebab, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text(l10n.salesAdjustTotal), findsNothing);
  });
}
