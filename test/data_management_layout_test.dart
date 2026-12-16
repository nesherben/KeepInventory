import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/features/sync/presentation/data_management_screen.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

Future<AppLocalizations> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const DataManagementScreen(),
    ),
  );
  await tester.pump();
  return AppLocalizations.delegate.load(const Locale('es'));
}

void main() {
  setUp(() => AppFlavor.debugStoreOverride = AppStore.github);
  tearDown(() => AppFlavor.debugStoreOverride = null);

  testWidgets('en móvil QR va primero y borrar queda al final', (tester) async {
    final l10n = await _pump(tester, const Size(400, 900));

    final qr = tester.getTopLeft(find.text(l10n.syncByQrTitle));
    final backup = tester.getTopLeft(find.text(l10n.backupNowTitle));
    final daily = tester.getTopLeft(find.text(l10n.backupAutoTitle));
    final restore = tester.getTopLeft(
      find.text(l10n.backupRestoreChooseAction),
    );
    final delete = tester.getTopLeft(find.text(l10n.databaseDeleteTitle));

    expect(qr.dy, lessThan(backup.dy));
    expect(backup.dy, lessThan(daily.dy));
    expect(daily.dy, lessThan(restore.dy));
    expect(restore.dy, lessThan(delete.dy));
  });

  testWidgets('en tablet la copia (estado y diaria) va a la izquierda; QR, '
      'exportar y restaurar a la derecha y borrar al final', (tester) async {
    final l10n = await _pump(tester, const Size(1280, 900));

    final qr = tester.getTopLeft(find.text(l10n.syncByQrTitle));
    final backup = tester.getTopLeft(find.text(l10n.backupNowTitle));
    final daily = tester.getTopLeft(find.text(l10n.backupAutoTitle));
    final restore = tester.getTopLeft(
      find.text(l10n.backupRestoreChooseAction),
    );
    final delete = tester.getTopLeft(find.text(l10n.databaseDeleteTitle));

    final export = tester.getTopLeft(find.text(l10n.exportTitle));

    // Las dos columnas empiezan a la misma altura
    expect(
      tester.getTopLeft(find.text(l10n.dataBackupSection.toUpperCase())).dy,
      tester.getTopLeft(find.text(l10n.dataSyncSection.toUpperCase())).dy,
    );
    expect(qr.dx, greaterThan(backup.dx));
    expect(daily.dx, lessThan(qr.dx));
    expect(daily.dy, greaterThan(backup.dy));
    expect(export.dx, greaterThan(daily.dx));
    expect(export.dy, greaterThan(qr.dy));
    expect(restore.dx, export.dx);
    expect(restore.dy, greaterThan(export.dy));
    // Borrar, al final y desde la izquierda
    expect(delete.dx, lessThan(qr.dx));
    expect(delete.dy, greaterThan(restore.dy));
    expect(delete.dy, greaterThan(daily.dy));
    // Rejilla: la copia diaria y restaurar empiezan a la misma altura.
    final dailyLabel = tester.getTopLeft(
      find.text(l10n.backupAutoSectionTitle.toUpperCase()),
    );
    final restoreLabel = tester.getTopLeft(
      find.text(l10n.backupRestoreTitle.toUpperCase()),
    );
    expect(dailyLabel.dy, restoreLabel.dy);
  });

  testWidgets('en la versión de GitHub no aparece Google Drive', (
    tester,
  ) async {
    final l10n = await _pump(tester, const Size(400, 900));

    expect(find.text(l10n.backupAutoTitle), findsOneWidget);
    expect(find.text(l10n.driveSectionTitle.toUpperCase()), findsNothing);
  });
}
