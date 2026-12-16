import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/backup_restore_service.dart';
import 'package:keepinventory/core/services/backup_validator.dart';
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
        loadCopies: () async => const [],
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

  group('volver a una copia anterior', () {
    final copy = RescueCopy(
      file: File('copia.db'),
      info: BackupInfo(
        path: 'copia.db',
        modified: DateTime(2026, 12, 16, 9, 30),
        sizeBytes: 2048,
        products: 3,
        sales: 5,
      ),
    );

    Future<void> pumpApp(
      WidgetTester tester, {
      required List<RescueCopy> copies,
      required Future<RestoreStatus> Function(File) restore,
      Future<void> Function()? onRetry,
    }) async {
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(
        StartupErrorApp(
          onRetry: onRetry ?? () async {},
          loadCopies: () async => copies,
          restore: restore,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('sin copias no se ofrece', (tester) async {
      await pumpApp(
        tester,
        copies: const [],
        restore: (_) async => RestoreStatus.restored,
      );

      expect(find.text('Volver a una copia anterior'), findsNothing);
    });

    testWidgets('elige una copia, confirma, restaura y vuelve a arrancar', (
      tester,
    ) async {
      File? restored;
      var retries = 0;
      await pumpApp(
        tester,
        copies: [copy],
        restore: (file) async {
          restored = file;
          return RestoreStatus.restored;
        },
        onRetry: () async => retries++,
      );

      await tester.tap(find.text('Volver a una copia anterior'));
      await tester.pumpAndSettle();
      expect(find.text('Elige una copia'), findsOneWidget);
      await tester.tap(find.textContaining('16/12/2026 09:30'));
      await tester.pumpAndSettle();
      expect(find.text('¿Restaurar esta copia?'), findsOneWidget);
      await tester.tap(find.text('Sustituir datos'));
      await tester.pumpAndSettle();

      expect(restored, copy.file);
      expect(retries, 1);
    });

    testWidgets('si la copia no vale, avisa y sigue en la pantalla', (
      tester,
    ) async {
      var retries = 0;
      await pumpApp(
        tester,
        copies: [copy],
        restore: (_) async => RestoreStatus.invalid,
        onRetry: () async => retries++,
      );

      await tester.tap(find.text('Volver a una copia anterior'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('16/12/2026 09:30'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sustituir datos'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(retries, 0);
      expect(
        find.text('La copia está dañada o no es de KeepInventory'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });
  });
}
