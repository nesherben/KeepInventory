import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/core/services/app_version.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/features/dashboard/presentation/widgets/dashboard_chart.dart';
import 'package:keepinventory/features/sales/domain/offer_savings.dart';
import 'package:keepinventory/features/sales/presentation/history_screen.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// DASH-018 y DASH-019: del balance a los tickets y lo dejado de ganar
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  AppVersion.currentForTesting = '0.0.0-test';
  late AppLocalizations l;

  setUpAll(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppPreferences.privacyModeEnabled.value = false;
    FeedbackService.debugEvents = [];
  });
  tearDown(() => FeedbackService.debugEvents = null);

  Widget app(Widget home) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: home,
  );

  testWidgets('el detalle desglosa las ofertas y abre los tickets', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 2200);
    addTearDown(tester.view.reset);
    String? opened;
    await tester.pumpWidget(
      app(
        FullScreenChartScreen(
          dailySales: const {'2026-12-01': 50, 'Mercado': 200},
          dailyNetProfits: const {'2026-12-01': 20, 'Mercado': 90},
          offersPerGroup: const {
            'Mercado': [
              OfferSaving('3 por 12 €', 30),
              OfferSaving('Desayuno', 10, isCombo: true),
            ],
          },
          onOpenTickets: (key) => opened = key,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l.offersLostSection), findsOneWidget);
    expect(find.text('40,00 €'), findsOneWidget);
    expect(find.text('75 %'), findsOneWidget);
    expect(find.text('25 %'), findsOneWidget);
    await tester.tap(find.text(l.summaryOpenTickets));
    expect(opened, 'Mercado');

    // Un día sin ofertas: sin apartado, y el botón abre ese día
    await tester.tap(find.text(l.chartDays));
    await tester.pumpAndSettle();
    expect(find.text(l.offersLostSection), findsNothing);
    await tester.tap(find.text(l.summaryOpenTickets));
    expect(opened, '2026-12-01');
  });

  group('Tickets y ferias', () {
    late Directory dir;
    setUpAll(() async {
      dir = await Directory.systemTemp.createTemp('ki_open_group');
      await databaseFactory.setDatabasesPath(dir.path);
      final db = await DatabaseHelper.instance.database;
      Future<void> sale(int id, String date, {String? fair, int hidden = 0}) =>
          db.insert('sales', {
            'id': id,
            'date': '${date}T10:00:00.000',
            'total_amount': 5.0,
            'fair_name': fair,
            'payment_method': 'cash',
            'hidden': hidden,
          });
      for (var d = 1; d <= 25; d++) {
        await sale(d, '2026-12-${'$d'.padLeft(2, '0')}');
      }
      await sale(100, '2026-10-05', fair: 'Feria lejana');
      await sale(101, '2026-10-01', fair: 'Feria oculta', hidden: 1);
    });
    tearDownAll(() async {
      await DatabaseHelper.instance.close();
      await dir.delete(recursive: true);
    });

    for (final (size, name) in [
      (const Size(420, 900), 'móvil'),
      (const Size(1280, 800), 'tablet'),
    ]) {
      for (final (group, title, ticket) in [
        ('Feria lejana', 'Feria lejana', 100),
        ('2026-12-03', '03/12/2026', 3),
        ('Feria oculta', 'Feria oculta', 101),
      ]) {
        testWidgets('$name: abre «$group» desplegado y a la vista', (
          tester,
        ) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(app(HistoryScreen(initialGroup: group)));
          for (var i = 0; i < 40; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 5)),
            );
            await tester.pump(const Duration(milliseconds: 50));
          }
          expect(find.text(title).hitTestable(), findsWidgets);
          expect(find.text(l.ticketTitle('$ticket')), findsWidgets);
          // El más reciente ya no sale abierto
          expect(find.text(l.ticketTitle('25')), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        });
      }
      testWidgets('$name: filtra por ferias o días sueltos', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        Future<void> settle() async {
          for (var i = 0; i < 20; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 5)),
            );
            await tester.pump(const Duration(milliseconds: 50));
          }
        }

        await tester.pumpWidget(app(const HistoryScreen()));
        await settle();
        expect(find.text('25/12/2026'), findsWidgets);

        await tester.tap(find.text(l.chartFairs));
        await settle();
        // Sale abierta la feria más reciente y ningún día
        expect(find.text('Feria lejana'), findsWidgets);
        expect(find.text(l.ticketTitle('100')), findsWidgets);
        expect(find.text('25/12/2026'), findsNothing);

        await tester.enterText(find.byType(TextField), 'nada');
        await settle();
        expect(find.text(l.historyNoResults), findsOneWidget);
        await tester.enterText(find.byType(TextField), '');

        await tester.tap(find.text(l.chartDays));
        await settle();
        expect(find.text('25/12/2026'), findsWidgets);
        expect(find.text('Feria lejana'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  });
}
