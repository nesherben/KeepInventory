import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/core/shared_widgets/privacy_toggle.dart';
import 'package:shared_preferences/shared_preferences.dart';

// DASH-005: los importes funden la cifra con «•••» al ritmo del ojo
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppPreferences.privacyModeEnabled.value = false;
  });

  Widget app(Widget child, {bool reduce = false}) => MaterialApp(
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
      child: c!,
    ),
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('cifra ↔ oculto se funden; otros cambios, al momento', (
    tester,
  ) async {
    await tester.pumpWidget(app(const AmountText('12,00 €')));
    await tester.pumpWidget(app(const AmountText('•••••• €')));
    await tester.pump(const Duration(milliseconds: 150));
    // A mitad: las dos a la vez, fundiéndose
    expect(find.text('12,00 €'), findsOneWidget);
    expect(find.text('•••••• €'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('12,00 €'), findsNothing);

    // Un cambio de cifra (p. ej. al contar) no funde
    await tester.pumpWidget(app(const AmountText('1,00 €')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(const AmountText('2,00 €')));
    await tester.pump();
    expect(find.text('1,00 €'), findsNothing);
    expect(find.text('2,00 €'), findsOneWidget);
  });

  testWidgets('sin animaciones del sistema cambia al momento', (tester) async {
    await tester.pumpWidget(app(const AmountText('12,00 €'), reduce: true));
    await tester.pumpWidget(app(const AmountText('•••••• €'), reduce: true));
    await tester.pump();
    expect(find.text('12,00 €'), findsNothing);
  });

  testWidgets('el ojo cambia al tocar y los importes al cerrar el párpado', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    PrivacyToggle.toggle(ctx);
    expect(PrivacyToggle.eyeClosed.value, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(AppPreferences.privacyModeEnabled.value, isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    expect(AppPreferences.privacyModeEnabled.value, isTrue);

    // Al abrir, los importes vuelven enseguida
    PrivacyToggle.toggle(ctx);
    expect(PrivacyToggle.eyeClosed.value, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(AppPreferences.privacyModeEnabled.value, isFalse);
  });
}
