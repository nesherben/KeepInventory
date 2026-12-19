import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/features/tutorial/presentation/tutorial_screen.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpTutorial(WidgetTester tester) async {
    const locale = Locale('es');
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TutorialScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester, AppLocalizations l10n) async {
    await tester.tap(find.text(l10n.tutorialNext));
    await tester.pumpAndSettle();
  }

  /// Nº de frases de un texto (CORE-038: una o dos por página); un «?»
  /// suelto es el icono de ayuda, no el final de una frase
  int sentences(String text) =>
      RegExp(r'(?<!\s)[.!?](\s|$)').allMatches(text.trim()).length;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FeedbackService.debugEvents = [];
  });

  tearDown(() {
    AppFlavor.debugStoreOverride = null;
    FeedbackService.debugEvents = null;
  });

  testWidgets('GitHub: three short pages, no barcodes, Play or Drive', (
    tester,
  ) async {
    AppFlavor.debugStoreOverride = AppStore.github;
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    await pumpTutorial(tester);
    expect(find.text(l10n.tutorialWelcomeTitle), findsOneWidget);

    await next(tester, l10n);
    expect(find.text(l10n.tutorialFlowTitle), findsOneWidget);
    expect(find.text(l10n.tutorialFlowBody), findsOneWidget);

    await next(tester, l10n);
    expect(find.text(l10n.tutorialBackupTitle), findsOneWidget);
    expect(find.text(l10n.tutorialBackupBodyNoDrive), findsOneWidget);
    // Última página: ya no hay «Siguiente»
    expect(find.text(l10n.tutorialNext), findsNothing);
    expect(find.text(l10n.tutorialStart), findsOneWidget);
    expect(find.text(l10n.tutorialBarcodesTitle), findsNothing);

    for (final body in [
      l10n.tutorialWelcomeBody,
      l10n.tutorialFlowBody,
      l10n.tutorialBackupBodyNoDrive,
    ]) {
      expect(body, isNot(contains('Drive')));
      expect(body, isNot(contains('Play')));
    }
  });


  test('CORE-038: every page says it in one or two sentences', () async {
    for (final locale in const [Locale('es'), Locale('en')]) {
      final l10n = await AppLocalizations.delegate.load(locale);
      for (final body in [
        l10n.tutorialWelcomeBody,
        l10n.tutorialFlowBody,
        l10n.tutorialBackupBodyPlay,
        l10n.tutorialBackupBodyNoDrive,
      ]) {
        expect(sentences(body), inInclusiveRange(1, 2), reason: body);
      }
    }
  });
}
