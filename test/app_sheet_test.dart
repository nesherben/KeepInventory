import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/adaptive_form.dart';
import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';
import 'package:keepinventory/core/theme/app_theme.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// CORE-036: las hojas bajan enteras con el dedo, también desde el contenido
void main() {
  Future<void> open(
    WidgetTester tester,
    void Function(BuildContext context) show,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => show(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  Widget rows(int count) => ListView(
    shrinkWrap: true,
    children: [
      for (var i = 0; i < count; i++)
        SizedBox(height: 50, child: Text('fila $i')),
    ],
  );

  void form(BuildContext context) => AdaptiveForm.show<void>(
    context,
    builder: (_) => AdaptiveFormScaffold(
      title: 'formulario',
      actions: const [],
      child: Column(
        children: [
          const TextField(),
          for (var i = 0; i < 4; i++)
            SizedBox(height: 50, child: Text('fila $i')),
        ],
      ),
    ),
  );

  // La ventana: el fondo opaco que contiene el contenido
  double windowTop(WidgetTester tester) => tester
      .getTopLeft(
        find
            .descendant(
              of: find.byType(PullToCloseSheet),
              matching: find.byType(Material),
            )
            .first,
      )
      .dy;

  Future<void> pull(WidgetTester tester, Finder from, double distance) async {
    await tester.timedDrag(
      from,
      Offset(0, distance),
      const Duration(milliseconds: 800),
    );
    await tester.pumpAndSettle();
  }

  for (final (name, show) in [
    ('formulario', form),
    (
      'lista',
      (BuildContext c) =>
          showAppSheet<void>(context: c, builder: (_) => rows(5)),
    ),
  ]) {
    testWidgets('$name: la ventana baja con el dedo desde el contenido', (
      tester,
    ) async {
      await open(tester, show);
      final top = windowTop(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('fila 1')),
      );
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(windowTop(tester), greaterThan(top + 20));
      // Sin llegar al límite, vuelve a su sitio
      await tester.pump(const Duration(milliseconds: 500));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(windowTop(tester), top);

      await pull(tester, find.text('fila 1'), 250);
      expect(find.byType(PullToCloseSheet), findsNothing);
    });
  }

  testWidgets('con la lista bajada, tirar solo la desplaza', (tester) async {
    await open(
      tester,
      (c) => showAppSheet<void>(context: c, builder: (_) => rows(60)),
    );
    final top = windowTop(tester);
    await pull(tester, find.text('fila 5'), -300);
    expect(find.text('fila 0'), findsNothing);
    await pull(tester, find.text('fila 8'), 100);
    expect(windowTop(tester), top);
  });

  for (final count in [5, 60]) {
    testWidgets('con $count filas, subir se frena al final', (tester) async {
      await open(
        tester,
        (c) => showAppSheet<void>(context: c, builder: (_) => rows(count)),
      );
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).last)
          .position;
      for (var i = 0; i < 12; i++) {
        await tester.fling(find.byType(ListView), const Offset(0, -300), 3000);
        await tester.pump(const Duration(milliseconds: 50));
        expect(position.pixels, lessThanOrEqualTo(position.maxScrollExtent));
      }
      await tester.pumpAndSettle();
      expect(position.pixels, position.maxScrollExtent);
      expect(find.text('fila ${count - 1}'), findsOneWidget);
    });
  }

  testWidgets('la píldora cierra al tirar de ella', (tester) async {
    await open(tester, form);
    await tester.dragFrom(
      Offset(200, windowTop(tester) + 20),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PullToCloseSheet), findsNothing);
  });
}
