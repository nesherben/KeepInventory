import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/presentation/export_screen.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  late AppLocalizations l;
  setUpAll(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });

  Future<void> pump(WidgetTester tester, [ExportOptions? initial]) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ExportScreen(
          initial: initial ?? const ExportOptions(),
          loadFairs: () async => const ['Mercado'],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  FilledButton exportButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.ancestor(
      of: find.text(l.exportButton),
      matching: find.byWidgetPredicate((w) => w is FilledButton),
    ),
  );

  testWidgets('starts with sales and inventory, all time and Excel', (
    tester,
  ) async {
    await pump(tester);
    final boxes = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .toList();
    expect(boxes.map((b) => b.value), [true, true]);
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, l.exportPeriodAll),
          )
          .selected,
      isTrue,
    );
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    expect(find.text(l.exportRecommended), findsOneWidget);
    expect(exportButton(tester).onPressed, isNotNull);
  });

  testWidgets('nothing ticked disables the button and explains why', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(l.exportSales));
    await tester.pumpAndSettle();
    // Sin ventas desaparecen el periodo y los ocultos
    expect(find.text(l.exportPeriodSection.toUpperCase()), findsNothing);
    expect(find.byType(SwitchListTile), findsNothing);

    await tester.tap(find.text(l.exportInventory));
    await tester.pumpAndSettle();
    expect(find.text(l.exportPickOne), findsOneWidget);
    expect(exportButton(tester).onPressed, isNull);
  });

  testWidgets('opened from a fair group keeps that fair selected', (
    tester,
  ) async {
    await pump(
      tester,
      const ExportOptions(
        inventory: false,
        period: ExportPeriod.fair('Mercado'),
      ),
    );
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, l.exportPeriodFairNamed('Mercado')),
    );
    expect(chip.selected, isTrue);
    final boxes = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .toList();
    expect(boxes.map((b) => b.value), [true, false]);
  });
}
