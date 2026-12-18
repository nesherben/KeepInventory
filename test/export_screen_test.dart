import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/presentation/export_screen.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
          livePdfPreview: false,
          loadSales: () async => const [],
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
    final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes.map((b) => b.value), [true, true]);
    expect(find.text(l.exportPeriodAll), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    // Sin modos en GitHub
    expect(find.byType(SegmentedButton<ExportMode>), findsNothing);
    // En el móvil el formato es un desplegable: sale el PDF, el recomendado
    expect(find.textContaining(l.exportRecommended), findsOneWidget);
    expect(find.byIcon(Icons.unfold_more), findsOneWidget);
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
    expect(find.byType(Switch), findsNothing);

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
    expect(find.text(l.exportPeriodFairNamed('Mercado')), findsOneWidget);
    final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes.map((b) => b.value), [true, false]);
  });

  testWidgets('the period sheet offers the origin first, checked', (
    tester,
  ) async {
    await pump(
      tester,
      const ExportOptions(
        inventory: false,
        period: ExportPeriod.fair('Mercado'),
      ),
    );
    await tester.tap(find.text(l.exportPeriodFairNamed('Mercado')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text(l.exportPeriodThisMonth), findsOneWidget);
    await tester.tap(find.text(l.exportPeriodThisMonth));
    await tester.pumpAndSettle();
    expect(find.text(l.exportPeriodThisMonth), findsOneWidget);
    expect(find.text(l.exportPeriodFairNamed('Mercado')), findsNothing);
  });

  testWidgets('the summary says what file comes out', (tester) async {
    await pump(tester, const ExportOptions(format: ExportFormat.csv));
    expect(
      find.text(
        '${l.exportSummaryCsv(4)} · ${l.exportSummaryData} · '
        '${l.exportSummaryTickets(0)}',
      ),
      findsOneWidget,
    );
  });

  // CORE-014: guía de la pantalla, la primera vez y con el «?»
  testWidgets('the export guide shows the first time', (tester) async {
    SharedPreferences.setMockInitialValues({});
    AppPreferences.coachSeen.clear();
    AppPreferences.tutorialSeen = true;
    addTearDown(() => AppPreferences.tutorialSeen = false);
    await pump(tester);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    // En GitHub no hay modos: empieza por el periodo
    expect(find.text(l.coachExportPeriod), findsOneWidget);
    expect(AppPreferences.isCoachSeen('export'), isTrue);
  });

  testWidgets('on mobile the format is picked from a dropdown', (tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(
      find.byIcon(Icons.unfold_more),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byIcon(Icons.unfold_more));
    await tester.pumpAndSettle();
    // Las tres opciones con su explicación, el PDF primero
    expect(find.text(l.exportFormatXlsxHint), findsOneWidget);
    expect(find.text(l.exportFormatCsvHint), findsOneWidget);
    await tester.tap(find.text(l.exportFormatXlsx));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '${l.exportSummaryExcel} · ${l.exportSummaryData} · '
        '${l.exportSummaryTickets(0)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('GitHub has no preview, also on a tablet (one column)', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text(l.exportPreview), findsNothing);
    tester.view.physicalSize = const Size(2560, 1600);
    tester.view.devicePixelRatio = 2;
    await tester.pumpAndSettle();
    expect(find.text(l.exportPreview), findsNothing);
    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.text(l.exportButton), findsOneWidget);
  });
}
