import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/data/export_service.dart';
import 'package:keepinventory/features/export/presentation/widgets/export_done_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  group('uniqueName (EXP-006)', () {
    test('si no existe, el mismo nombre', () {
      expect(ExportService.uniqueName('a.xlsx', (_) => false), 'a.xlsx');
    });

    test('si existe, añade _2, _3… antes de la extensión', () {
      final taken = {'a.xlsx', 'a_2.xlsx'};
      expect(ExportService.uniqueName('a.xlsx', taken.contains), 'a_3.xlsx');
    });

    test('sin extensión', () {
      expect(ExportService.uniqueName('a', {'a'}.contains), 'a_2');
    });
  });

  test('mimeOf por extensión', () {
    expect(ExportService.mimeOf('x.PDF'), 'application/pdf');
    expect(ExportService.mimeOf('x.csv'), 'text/csv');
    expect(ExportService.mimeOf('x.xlsx'), contains('spreadsheetml'));
  });

  test('save guarda sin pisar la exportación anterior', () async {
    final dir = await Directory.systemTemp.createTemp('export_save');
    addTearDown(() => dir.delete(recursive: true));
    final service = ExportService();
    final file = ExportFile(
      'KeepInventory_ventas.csv',
      Uint8List.fromList([1]),
    );
    final first = await service.save([file], dir);
    final second = await service.save([
      ExportFile('KeepInventory_ventas.csv', Uint8List.fromList([2])),
    ], dir);

    expect(first.single.path, endsWith('KeepInventory_ventas.csv'));
    expect(second.single.path, endsWith('KeepInventory_ventas_2.csv'));
    expect(await first.single.readAsBytes(), [1]);
    expect(await second.single.readAsBytes(), [2]);
  });

  group('aviso de exportado', () {
    late AppLocalizations l;

    Future<void> pump(
      WidgetTester tester,
      List<File> files, {
      required Future<bool> Function(File) open,
      List<List<File>>? shared,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l = AppLocalizations.of(context)!;
              return Scaffold(
                body: TextButton(
                  onPressed: () => showExportDone(
                    context,
                    files: files,
                    shared: true,
                    open: open,
                    share: (all) async => shared?.add(all),
                  ),
                  child: const Text('go'),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('un archivo: Abrir lo abre directamente', (tester) async {
      final opened = <String>[];
      final shared = <List<File>>[];
      await pump(
        tester,
        [File('/x/KeepInventory_ventas_2026-12.xlsx')],
        open: (f) async {
          opened.add(f.path);
          return true;
        },
        shared: shared,
      );

      expect(find.text('KeepInventory_ventas_2026-12.xlsx'), findsOneWidget);
      expect(find.text(l.exportSavedShared), findsOneWidget);
      await tester.tap(find.text(l.exportOpen));
      await tester.pumpAndSettle();
      expect(opened, ['/x/KeepInventory_ventas_2026-12.xlsx']);

      await tester.tap(find.text(l.exportShare));
      await tester.pumpAndSettle();
      expect(shared.single.length, 1);
    });

    testWidgets('varios archivos: Abrir deja elegir cuál', (tester) async {
      final opened = <String>[];
      await pump(
        tester,
        [File('/x/a_ventas.csv'), File('/x/a_inventario.csv')],
        open: (f) async {
          opened.add(f.path);
          return true;
        },
      );

      await tester.tap(find.text(l.exportOpen));
      await tester.pumpAndSettle();
      expect(find.text(l.exportChooseFile), findsOneWidget);
      await tester.tap(find.text('a_inventario.csv').last);
      await tester.pumpAndSettle();
      expect(opened, ['/x/a_inventario.csv']);
    });

    testWidgets('sin app para abrirlo se avisa', (tester) async {
      await pump(tester, [File('/x/a.xlsx')], open: (_) async => false);
      await tester.tap(find.text(l.exportOpen));
      await tester.pump();
      expect(find.text(l.exportNoAppToOpen), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });
}
