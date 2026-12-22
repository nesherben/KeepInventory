import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';
import 'package:keepinventory/core/shared_widgets/trash_icon.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';

// CORE-023: diálogos que entran creciendo, aviso de borrar que se sacude y
// estados vacíos que aparecen con su icono saltando
void main() {
  late BuildContext ctx;
  Widget host(Widget body) => MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) {
          ctx = context;
          return body;
        },
      ),
    ),
  );

  testWidgets('el diálogo entra creciendo y devuelve su resultado', (
    tester,
  ) async {
    await tester.pumpWidget(host(const SizedBox()));
    final result = showAppDialog<bool>(
      context: ctx,
      builder: (context) => AlertDialog(
        title: const Text('¿Seguro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí'),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final scale = tester
        .widget<ScaleTransition>(
          find
              .ancestor(
                of: find.byType(AlertDialog),
                matching: find.byType(ScaleTransition),
              )
              .first,
        )
        .scale
        .value;
    expect(scale, lessThan(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('la papelera de borrar abre la tapa y luego queda cerrada', (
    tester,
  ) async {
    await tester.pumpWidget(host(const DeleteWarningIcon()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    double lid() => tester.widget<TrashIcon>(find.byType(TrashIcon)).open;
    expect(lid(), greaterThan(0));
    await tester.pumpAndSettle();
    expect(lid(), 0);
  });

  testWidgets('la papelera no se deforma dentro de un diálogo', (tester) async {
    await tester.pumpWidget(
      host(
        const AlertDialog(
          icon: DeleteWarningIcon(),
          title: Text('Borrar'),
          content: Text('Un texto largo que ensancha el diálogo entero'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final size = tester.getSize(
      find.descendant(
        of: find.byType(TrashIcon),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(size.width, size.height);
  });

  testWidgets('el estado vacío se anima otra vez al cambiar de icono', (
    tester,
  ) async {
    double shown(String text) => tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text(text), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    await tester.pumpWidget(
      host(const EmptyState(icon: Icons.sell, title: 'Sin promociones')),
    );
    await tester.pumpAndSettle();
    final before = tester.getCenter(find.byIcon(Icons.sell));

    const long =
        'Aún no hay combos. Crea uno para vender conjuntos a un '
        'precio fijo sin tener que montar packs, y sigue otra línea más';
    await tester.pumpWidget(
      host(const EmptyState(icon: Icons.extension, title: long)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(long), lessThan(1));
    await tester.pumpAndSettle();
    expect(shown(long), 1);
    // Con más líneas de texto, el icono no se mueve de sitio
    expect(tester.getCenter(find.byIcon(Icons.extension)), before);

    // Al buscar solo cambia el texto: sin parpadeo
    await tester.pumpWidget(
      host(const EmptyState(icon: Icons.extension, title: 'Sin resultados')),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(shown('Sin resultados'), 1);
  });

  testWidgets('el estado vacío cabe en un hueco bajo', (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          height: 210,
          child: EmptyState(icon: Icons.inbox, title: 'Una\nDos\nTres'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('el estado vacío aparece animado', (tester) async {
    await tester.pumpWidget(
      host(const EmptyState(icon: Icons.inbox, title: 'Sin productos')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final early = tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.text('Sin productos'),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(early, lessThan(1));
    await tester.pumpAndSettle();
    expect(find.text('Sin productos'), findsOneWidget);
  });
}
