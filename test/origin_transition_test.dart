import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/adaptive_form.dart';
import 'package:keepinventory/core/shared_widgets/discard_changes_guard.dart';
import 'package:keepinventory/core/shared_widgets/origin_transition.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// CORE-027: el botón de añadir crece hasta ser el formulario y vuelve a él
void main() {
  const phone = Size(400, 800);
  const tabletPortrait = Size(800, 1200);
  const tabletLandscape = Size(1280, 800);

  final fab = GlobalKey();
  late StateSetter update;
  late bool showFab;
  late bool dirty;

  Future<void> start(
    WidgetTester tester,
    Size size, {
    bool reduce = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    showFab = true;
    dirty = false;
    Future<void> open(BuildContext context, GlobalKey? origin) =>
        AdaptiveForm.show<void>(
          context,
          origin: origin,
          builder: (_) => DiscardChangesGuard(
            hasChanges: () => dirty,
            child: const AdaptiveFormScaffold(
              title: 'Nuevo',
              actions: [],
              child: TextField(key: Key('campo')),
            ),
          ),
        );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Scaffold(
              body: TextButton(
                onPressed: () => open(context, null),
                child: const Text('normal'),
              ),
              floatingActionButton: showFab
                  ? FloatingActionButton(
                      key: fab,
                      onPressed: () => open(context, fab),
                      child: const Icon(Icons.add),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }

  RenderOriginReveal reveal(WidgetTester tester) =>
      tester.renderObject(find.byType(OriginReveal));

  Rect panel(WidgetTester tester) => tester.getRect(
    find
        .ancestor(of: find.text('Nuevo'), matching: find.byType(Material))
        .first,
  );

  for (final (name, size) in [
    ('móvil', phone),
    ('tablet vertical', tabletPortrait),
    ('tablet apaisada', tabletLandscape),
  ]) {
    testWidgets('$name: sale del botón y acaba igual que sin origen', (
      tester,
    ) async {
      await start(tester, size);
      await tester.tap(find.text('normal'));
      await tester.pumpAndSettle();
      final expected = panel(tester);
      final field = tester.getRect(find.byKey(const Key('campo')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      final button = tester.getRect(find.byKey(fab));
      await tester.tap(find.byKey(fab));
      await tester.pump();
      expect(reveal(tester).visibleRect!.outerRect, button);
      await tester.pump(const Duration(milliseconds: 100));
      final mid = reveal(tester).visibleRect!.outerRect;
      expect(mid.width, greaterThan(button.width));
      expect(mid.width, lessThan(expected.width));
      await tester.pump(const Duration(milliseconds: 201));
      expect(reveal(tester).visibleRect, isNull);
      expect(panel(tester), expected);
      expect(tester.getRect(find.byKey(const Key('campo'))), field);

      // Cerrar: vuelve hacia el botón
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      final back = reveal(tester).visibleRect!.outerRect;
      expect((back.center - button.center).distance, lessThan(60));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sin botón al cerrar, se desvanece', (tester) async {
    await start(tester, phone);
    await tester.tap(find.byKey(fab));
    await tester.pumpAndSettle();
    update(() => showFab = false);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(reveal(tester).visibleRect, isNull);
    await tester.pumpAndSettle();
    expect(find.text('Nuevo'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('se puede tocar un campo mientras crece', (tester) async {
    await start(tester, phone);
    await tester.tap(find.byKey(fab));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    await tester.tap(find.byKey(const Key('campo')));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('sin animaciones se abre y se cierra al momento', (tester) async {
    await start(tester, phone, reduce: true);
    await tester.tap(find.byKey(fab));
    await tester.pump();
    await tester.pump();
    expect(reveal(tester).visibleRect, isNull);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump();
    expect(find.text('Nuevo'), findsNothing);
  });

  // CORE-021 también vale para el panel que sale del botón
  for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
    ('atrás', (t) async => t.binding.handlePopRoute()),
    ('tocar fuera', (t) => t.tapAt(const Offset(200, 20))),
    (
      'arrastrar',
      (t) => t.timedDragFrom(
        panel(t).topCenter.translate(0, 24),
        const Offset(0, 400),
        const Duration(milliseconds: 200),
      ),
    ),
  ]) {
    testWidgets('$name con cambios pregunta y sigue completo', (tester) async {
      await start(tester, phone);
      await tester.tap(find.byKey(fab));
      await tester.pumpAndSettle();
      final before = panel(tester);
      dirty = true;
      await leave(tester);
      await tester.pumpAndSettle();
      final l10n = await AppLocalizations.delegate.load(const Locale('es'));
      expect(find.text(l10n.discardChangesTitle), findsOneWidget);
      await tester.tap(find.text(l10n.discardChangesStay));
      await tester.pumpAndSettle();
      expect(reveal(tester).visibleRect, isNull);
      expect(panel(tester), before);
    });
  }

  // DASH-017: el gráfico crece desde su tarjeta y al volver se encoge
  group('pantalla desde una tarjeta', () {
    final card = GlobalKey();

    Future<void> openPage(WidgetTester tester, {bool reduce = false}) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = phone;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
            child: child!,
          ),
          home: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => SizedBox(
                  key: card,
                  width: 300,
                  height: 80,
                  child: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      OriginPageRoute<void>(
                        context: context,
                        origin: card,
                        builder: (_) =>
                            Scaffold(appBar: AppBar(title: const Text('G'))),
                      ),
                    ),
                    child: const Text('tarjeta'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('tarjeta'));
      await tester.pump();
      await tester.pump(); // el primer fotograma va oculto (Hero)
    }

    testWidgets('crece desde la tarjeta y vuelve a ella', (tester) async {
      await openPage(tester);
      const origin = Rect.fromLTWH(50, 360, 300, 80);
      expect(reveal(tester).visibleRect!.outerRect, origin);
      await tester.pumpAndSettle();
      expect(reveal(tester).visibleRect, isNull);

      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final half = reveal(tester).visibleRect!.outerRect;
      expect(half.height, inExclusiveRange(80, 800));
      // El Inicio se ve detrás mientras tanto
      expect(find.text('tarjeta'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('G'), findsNothing);
    });

    testWidgets('sin animaciones es inmediata', (tester) async {
      await openPage(tester, reduce: true);
      await tester.pump();
      expect(reveal(tester).visibleRect, isNull);
    });
  });
}
