import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/dashboard/presentation/widgets/update_available_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('closes and starts the background download', (tester) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    var started = 0;

    await tester.pumpWidget(
      _TestApp(
        locale: locale,
        dialog: UpdateAvailableDialog(
          version: '2.0.0',
          notes: 'Cambios incluidos',
          onUpdate: () => started++,
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text(localizations.updateBackgroundHint), findsOneWidget);
    await tester.tap(find.text(localizations.updateNow));
    await tester.pumpAndSettle();

    expect(started, 1);
    expect(find.text(localizations.updateAvailableBody), findsNothing);
  });

  testWidgets('closes without starting a download when later is chosen', (
    tester,
  ) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    var downloadStarted = false;

    await tester.pumpWidget(
      _TestApp(
        locale: locale,
        dialog: UpdateAvailableDialog(
          version: '2.0.0',
          notes: 'Cambios incluidos',
          onUpdate: () => downloadStarted = true,
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(localizations.later));
    await tester.pumpAndSettle();

    expect(downloadStarted, isFalse);
    expect(find.text(localizations.updateAvailableBody), findsNothing);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.locale, required this.dialog});

  final Locale locale;
  final Widget dialog;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () =>
                showDialog<void>(context: context, builder: (_) => dialog),
            child: const Text('Abrir'),
          ),
        ),
      ),
    );
  }
}
