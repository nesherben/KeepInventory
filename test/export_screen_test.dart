import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/presentation/export_screen.dart';
import 'package:keepinventory/features/export/presentation/widgets/export_option_widgets.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppLocalizations l;
  // La pantalla de GitHub (sin modos ni vista previa), se compile como se compile
  setUp(() => AppFlavor.debugStoreOverride = AppStore.github);
  tearDown(() => AppFlavor.debugStoreOverride = null);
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
    // Ocultos y desactivados, incluidos por defecto (EXP-002, EXP-003)
    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.map((s) => s.value), [true, true]);
    expect(find.text(l.exportHiddenTitle), findsOneWidget);
    expect(find.text(l.exportInactiveTitle), findsOneWidget);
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
    // Sin ventas desaparecen el periodo y los ocultos; quedan los
    // desactivados del inventario (EXP-003)
    expect(find.text(l.exportPeriodSection.toUpperCase()), findsNothing);
    expect(find.text(l.exportHiddenTitle), findsNothing);
    expect(find.byType(Switch), findsOneWidget);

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
    // y el contador solo cuenta los pasos que hay (sin modo ni vista previa)
    expect(find.text(l.coachStepCount(1, 3)), findsOneWidget);
    expect(AppPreferences.isCoachSeen('export'), isTrue);
  });

  Future<void> openFormat(WidgetTester tester) async {
    final row = find.byType(ExportDropdownRow<ExportFormat>);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  testWidgets('mobile format picker opens a sheet with every option', (
    tester,
  ) async {
    await pump(tester);
    await openFormat(tester);
    // Las tres opciones con su explicación, enteras en la hoja
    expect(find.text(l.exportFormatXlsxHint), findsOneWidget);
    expect(find.text(l.exportFormatCsvHint), findsOneWidget);
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(
      tester.getRect(find.text(l.exportFormatCsvHint)).bottom,
      lessThan(screen.height),
    );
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

  testWidgets('EXP-001: period goes before format on mobile and tablet', (
    tester,
  ) async {
    await pump(tester);
    double top(String text) =>
        tester.getTopLeft(find.text(text.toUpperCase())).dy;
    expect(top(l.exportPeriodSection), lessThan(top(l.exportFormatSection)));
    tester.view.physicalSize = const Size(2560, 1600);
    tester.view.devicePixelRatio = 2;
    await tester.pumpAndSettle();
    expect(top(l.exportPeriodSection), lessThan(top(l.exportFormatSection)));
  });

  testWidgets('EXP-001: format options keep side margins', (tester) async {
    await pump(tester);
    await openFormat(tester);
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final text = tester.getRect(find.text(l.exportFormatCsvHint));
    final icon = tester.getRect(
      find.descendant(
        of: find.ancestor(
          of: find.text(l.exportFormatCsvHint),
          matching: find.byType(ListTile),
        ),
        matching: find.byIcon(Icons.description_outlined),
      ),
    );
    expect(icon.left, greaterThanOrEqualTo(16));
    expect(screen.width - text.right, greaterThanOrEqualTo(16));
  });

  testWidgets('EXP-003: inventory only keeps the deactivated switch', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(l.exportSales));
    await tester.pumpAndSettle();
    expect(find.text(l.exportHiddenTitle), findsNothing);
    expect(find.text(l.exportInactiveTitle), findsOneWidget);
    await tester.tap(find.text(l.exportInactiveTitle));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    // El subtítulo dice lo que pasa ahora, no lo que pasa por defecto
    expect(find.text(l.exportInactiveOff), findsOneWidget);
    expect(find.text(l.exportInactiveHint), findsNothing);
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
