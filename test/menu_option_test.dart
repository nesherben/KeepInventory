import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/menu_option.dart';
import 'package:keepinventory/core/theme/app_theme.dart';

void main() {
  testWidgets('CORE-039: el menú sale bajo su botón y marca la actual', (
    tester,
  ) async {
    int? chosen;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: PopupMenuButton<int>(
              onSelected: (v) => chosen = v,
              itemBuilder: (_) => [
                MenuOption(value: 1, label: 'Todas', selected: true),
                MenuOption(
                  value: 2,
                  label: 'Tazas',
                  hint: 'Con detalle',
                  selected: false,
                ),
              ],
              child: const Text('Categoría'),
            ),
          ),
        ),
      ),
    );
    final button = tester.getRect(find.text('Categoría'));
    await tester.tap(find.text('Categoría'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Con detalle'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Todas')).dy,
      greaterThan(button.bottom),
    );
    expect(
      tester.getSemantics(find.text('Todas')),
      isSemantics(isChecked: true, label: 'Todas'),
    );

    await tester.tap(find.text('Tazas'));
    await tester.pumpAndSettle();
    expect(chosen, 2);
    expect(find.text('Todas'), findsNothing);
  });
}
