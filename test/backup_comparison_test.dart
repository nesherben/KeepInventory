import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/backup_summary.dart';
import 'package:keepinventory/core/theme/app_colors.dart';
import 'package:keepinventory/features/sync/presentation/widgets/restore_confirm_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

BackupSummary _data(int products, int sales, {DateTime? lastSale}) =>
    BackupSummary(
      products: products,
      sales: sales,
      lastSale: lastSale,
      schemaVersion: DatabaseHelper.schemaVersion,
    );

void main() {
  test('solo avisa de lo que la copia tiene de menos', () {
    final fewer = BackupComparison(
      current: _data(47, 120),
      backup: _data(45, 112),
    );
    expect((fewer.missingProducts, fewer.missingSales), (2, 8));

    final mixed = BackupComparison(current: _data(5, 9), backup: _data(6, 7));
    expect((mixed.missingProducts, mixed.missingSales), (0, 2));

    final same = BackupComparison(current: _data(5, 9), backup: _data(5, 9));
    expect((same.missingProducts, same.missingSales), (0, 0));

    final empty = BackupComparison(current: null, backup: _data(5, 9));
    expect((empty.missingProducts, empty.missingSales), (0, 0));
  });

  test('mismo contenido: cantidades y última venta', () {
    final day = DateTime(2026, 12, 1);
    expect(
      _data(1, 2, lastSale: day).sameContent(_data(1, 2, lastSale: day)),
      isTrue,
    );
    expect(_data(1, 2, lastSale: day).sameContent(_data(1, 2)), isFalse);
    expect(_data(1, 2).sameContent(_data(1, 3)), isFalse);
  });

  Future<AppLocalizations> open(
    WidgetTester tester,
    BackupComparison comparison, {
    int? downloadBytes,
  }) async {
    const locale = Locale('es');
    // Móvil estrecho con la letra más grande que admite la app
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showRestoreConfirmDialog(
              context,
              comparison: comparison,
              date: DateTime(2026, 12, 20, 14, 5),
              downloadBytes: downloadBytes,
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return AppLocalizations.delegate.load(locale);
  }

  testWidgets('compara las dos columnas y avisa de lo que falta', (
    tester,
  ) async {
    final l10n = await open(
      tester,
      BackupComparison(
        current: _data(47, 120, lastSale: DateTime(2026, 12, 20, 13)),
        backup: _data(45, 112, lastSale: DateTime(2026, 12, 18, 19, 30)),
      ),
      downloadBytes: 12 * 1024 * 1024,
    );

    expect(find.text(l10n.backupCompareNow), findsOneWidget);
    for (final value in ['47', '45', '120', '112', '18/12/2026 19:30']) {
      expect(find.text(value), findsOneWidget);
    }
    final warning = tester.widget<Text>(find.text(l10n.backupFewerBoth(8, 2)));
    expect(warning.style?.color, AppColors.warningFor(Brightness.light));
    expect(
      find.text(l10n.backupRestoreDownloadSize('12,0 MB')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('con el móvil vacío enseña solo la copia', (tester) async {
    final l10n = await open(
      tester,
      BackupComparison(current: null, backup: _data(45, 0)),
    );

    expect(find.text(l10n.backupCompareNow), findsNothing);
    expect(find.text(l10n.backupCompareCopy), findsOneWidget);
    expect(find.text('45'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });
}
