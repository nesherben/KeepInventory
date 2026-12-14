import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/startup_error_app.dart';

// CORE-034: si falla el arranque se ve el error y se puede reintentar
void main() {
  testWidgets('enseña el error, reintenta una vez y vuelve si falla', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    var calls = 0;
    final attempt = Completer<void>();
    await tester.pumpWidget(
      StartupErrorApp(
        onRetry: () {
          calls++;
          return attempt.future;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No se ha podido abrir la app'), findsOneWidget);
    expect(find.textContaining('No desinstales'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);

    attempt.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
