import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('the +/- buttons have a name and work from TalkBack', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var value = 2;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => QuantityStepper(
              label: '$value',
              onIncrement: () => setState(() => value++),
              onDecrement: () => setState(() => value--),
            ),
          ),
        ),
      ),
    );

    // Pulsar con la acción de accesibilidad, no con el dedo
    tester.semantics.tap(find.semantics.byLabel('Añadir uno'));
    await tester.pump();
    expect(value, 3);

    tester.semantics.tap(find.semantics.byLabel('Quitar uno'));
    await tester.pump();
    expect(value, 2);

    final node = tester.getSemantics(find.bySemanticsLabel('Quitar uno'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });
}
