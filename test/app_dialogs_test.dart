import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';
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

  testWidgets('el icono de borrar se sacude y luego queda quieto', (
    tester,
  ) async {
    await tester.pumpWidget(host(const DeleteWarningIcon()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    Transform rot() => tester.widget<Transform>(
      find
          .descendant(
            of: find.byType(DeleteWarningIcon),
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(rot().transform.isIdentity(), isFalse);
    await tester.pumpAndSettle();
    expect(rot().transform.isIdentity(), isTrue);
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
