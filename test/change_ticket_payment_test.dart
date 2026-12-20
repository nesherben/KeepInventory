import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/features/sales/data/datasources/sale_local_datasource.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/features/sales/presentation/widgets/change_payment_sheet.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppLocalizations l;
  setUpAll(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });

  test('solo cambia el método del ticket indicado', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    PackageInfo.setMockInitialValues(
      appName: 'KeepInventory',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final dir = await Directory.systemTemp.createTemp('ki_payment');
    await databaseFactory.setDatabasesPath(dir.path);
    addTearDown(() async {
      await DatabaseHelper.instance.close();
      await dir.delete(recursive: true);
    });
    final db = await DatabaseHelper.instance.database;
    for (final id in [1, 2]) {
      await db.insert('sales', {
        'id': id,
        'date': '2026-12-20T10:00:00.000',
        'total_amount': 10.0,
        'payment_method': 'cash',
      });
    }
    final before = await db.query('sales', where: 'id = 1');

    final source = SaleLocalDatasource();
    await source.setSalePaymentMethod(1, PaymentMethod.card);

    final after = await db.query('sales', where: 'id = 1');
    expect(after.single, {...before.single, 'payment_method': 'card'});
    final totals = PaymentMethod.totalsOf(await source.getSales());
    expect(totals[PaymentMethod.cash], 10);
    expect(totals[PaymentMethod.card], 10);
  });

  group('hoja', () {
    PaymentMethod? chosen;
    var closed = false;

    Future<void> open(WidgetTester tester, PaymentMethod current) async {
      SharedPreferences.setMockInitialValues({});
      chosen = null;
      closed = false;
      final sale = Sale(
        id: 8,
        date: DateTime(2026, 12, 20),
        totalAmount: 10,
        items: const [],
        paymentMethod: current,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  chosen = await showChangePaymentSheet(context, sale);
                  closed = true;
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('devuelve el método elegido', (tester) async {
      await open(tester, PaymentMethod.cash);
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.tap(find.text(l.paymentCard));
      await tester.pumpAndSettle();
      expect(chosen, PaymentMethod.card);
    });

    testWidgets('elegir el mismo no cambia nada', (tester) async {
      await open(tester, PaymentMethod.cash);
      await tester.tap(find.text(l.paymentCash));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(chosen, isNull);
    });

    testWidgets('sin método registrado no marca ninguno', (tester) async {
      await open(tester, PaymentMethod.unspecified);
      expect(find.byIcon(Icons.check), findsNothing);
      expect(find.text(l.paymentUnspecified), findsNothing);
    });
  });
}
