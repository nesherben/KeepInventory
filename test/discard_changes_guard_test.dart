import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/adaptive_form.dart';
import 'package:keepinventory/core/shared_widgets/discard_changes_guard.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  /// Abre un "formulario" protegido por la guarda sobre una pantalla base.
  Future<void> openForm(WidgetTester tester, {required bool changes}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (formContext) => DiscardChangesGuard(
                    hasChanges: () => changes,
                    child: Scaffold(
                      body: Column(
                        children: [
                          const Text('formulario'),
                          TextButton(
                            onPressed: () => Navigator.pop(formContext),
                            child: const Text('Cancelar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('formulario'), findsOneWidget);
  }

  /// El botón atrás del sistema (pasa por maybePop, como deslizar o tocar fuera).
  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('atrás sin cambios cierra sin preguntar', (tester) async {
    await openForm(tester, changes: false);
    await pressBack(tester);
    expect(find.text(l10n.discardChangesTitle), findsNothing);
    expect(find.text('formulario'), findsNothing);
  });

  testWidgets('atrás con cambios pregunta; «Seguir editando» no cierra', (
    tester,
  ) async {
    await openForm(tester, changes: true);
    await pressBack(tester);
    expect(find.text(l10n.discardChangesTitle), findsOneWidget);

    await tester.tap(find.text(l10n.discardChangesStay));
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardChangesTitle), findsNothing);
    expect(find.text('formulario'), findsOneWidget);
  });

  testWidgets('atrás con cambios y «Descartar» cierra', (tester) async {
    await openForm(tester, changes: true);
    await pressBack(tester);
    await tester.tap(find.text(l10n.discardChangesLeave));
    await tester.pumpAndSettle();
    expect(find.text('formulario'), findsNothing);
  });

  testWidgets('Cancelar (Navigator.pop) descarta sin preguntar', (
    tester,
  ) async {
    await openForm(tester, changes: true);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardChangesTitle), findsNothing);
    expect(find.text('formulario'), findsNothing);
  });

  group('panel inferior: arrastrar hacia abajo pasa por la guarda', () {
    Future<void> openSheet(WidgetTester tester, {required bool changes}) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => AdaptiveForm.show<void>(
                  context,
                  builder: (_) => DiscardChangesGuard(
                    hasChanges: () => changes,
                    child: const AdaptiveFormScaffold(
                      title: 'formulario',
                      actions: [],
                      child: SizedBox(height: 300),
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('formulario'), findsOneWidget);
    }

    Future<void> dragDown(WidgetTester tester) async {
      // La píldora está justo encima del título
      final title = tester.getTopLeft(find.text('formulario'));
      await tester.dragFrom(Offset(200, title.dy - 20), const Offset(0, 500));
      await tester.pumpAndSettle();
    }

    testWidgets('sin cambios cierra', (tester) async {
      await openSheet(tester, changes: false);
      await dragDown(tester);
      expect(find.text('formulario'), findsNothing);
    });

    testWidgets(
      'con cambios pregunta y «Seguir editando» lo deja en su sitio',
      (tester) async {
        await openSheet(tester, changes: true);
        final before = tester.getTopLeft(find.text('formulario'));
        await dragDown(tester);
        expect(find.text(l10n.discardChangesTitle), findsOneWidget);
        await tester.tap(find.text(l10n.discardChangesStay));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.text('formulario')), before);
      },
    );
  });
}
