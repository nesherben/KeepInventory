import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// DASH-017: la pantalla modal se cierra tirando hacia abajo
void main() {
  late ScrollController scroll;

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => PullToCloseScreen(
                  title: const Text('Modal'),
                  body: Builder(
                    builder: (context) => ListView(
                      controller: scroll,
                      physics: PullToCloseScreen.physicsOf(context),
                      children: [
                        for (var i = 0; i < 40; i++)
                          SizedBox(height: 50, child: Text('fila $i')),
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
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  bool isOpen() => find.text('Modal').evaluate().isNotEmpty;

  testWidgets('tirar de la cabecera cierra', (tester) async {
    await open(tester);
    await tester.timedDrag(
      find.text('Modal'),
      const Offset(0, 300),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(isOpen(), isFalse);
  });

  testWidgets('tirar de la lista arriba del todo cierra', (tester) async {
    await open(tester);
    await tester.timedDrag(
      find.text('fila 3'),
      const Offset(0, 300),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(isOpen(), isFalse);
  });

  testWidgets('un tirón corto vuelve a su sitio', (tester) async {
    await open(tester);
    final top = tester.getTopLeft(find.text('Modal')).dy;
    await tester.timedDrag(
      find.text('fila 3'),
      const Offset(0, 80),
      const Duration(milliseconds: 800),
    );
    await tester.pumpAndSettle();
    expect(isOpen(), isTrue);
    expect(tester.getTopLeft(find.text('Modal')).dy, top);
  });

  testWidgets('con la lista bajada, tirar solo la desplaza', (tester) async {
    await open(tester);
    scroll.jumpTo(900);
    await tester.pump();
    await tester.timedDrag(
      find.text('fila 20'),
      const Offset(0, 300),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(isOpen(), isTrue);
    expect(scroll.offset, lessThan(900));
  });

  testWidgets('subir el dedo antes de soltar lo devuelve', (tester) async {
    await open(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('fila 3')),
    );
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 25));
      await tester.pump(const Duration(milliseconds: 20));
    }
    for (var i = 0; i < 12; i++) {
      await gesture.moveBy(const Offset(0, -25));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(isOpen(), isTrue);
  });
}
