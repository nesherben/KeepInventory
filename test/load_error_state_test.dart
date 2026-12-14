import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/app_version.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/features/dashboard/presentation/dashboard_screen.dart';
import 'package:keepinventory/features/history/presentation/history_screen.dart';
import 'package:keepinventory/features/inventory/presentation/categories_screen.dart';
import 'package:keepinventory/features/inventory/presentation/inventory_screen.dart';
import 'package:keepinventory/features/packs/presentation/packs_screen.dart';
import 'package:keepinventory/features/promotions/presentation/promotions_screen.dart';
import 'package:keepinventory/features/sales/presentation/history_screen.dart';
import 'package:keepinventory/features/sales/presentation/sales_screen.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// CORE-032: si no se pueden leer los datos, se dice y se puede reintentar
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  AppVersion.currentForTesting = '0.0.0-test';

  late Directory tempDir;
  late Database db;
  late AppLocalizations l10n;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('load_error_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    db = await DatabaseHelper.instance.database;
    await db.insert('products', {
      'name': 'Camiseta',
      'units': 10,
      'price': 5.0,
      'cost': 1.0,
    });
    await db.insert('sales', {
      'date': DateTime.now().toIso8601String(),
      'total_amount': 12.0,
      'payment_method': 'cash',
    });
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Sin buscador de actualizaciones (red) en Inicio
    AppFlavor.debugStoreOverride = AppStore.play;
    FeedbackService.debugEvents = [];
  });

  tearDown(() {
    AppFlavor.debugStoreOverride = null;
    FeedbackService.debugEvents = null;
  });

  tearDownAll(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  /// Deja terminar las lecturas reales de la base de datos.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 25; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> breakTable(WidgetTester tester, String table) =>
      tester.runAsync(() => db.execute('ALTER TABLE $table RENAME TO broken'));

  Future<void> repairTable(WidgetTester tester, String table) =>
      tester.runAsync(() => db.execute('ALTER TABLE broken RENAME TO $table'));

  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(1080, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
    await settle(tester);
  }

  /// Cierra la pantalla y agota los avisos y sus temporizadores.
  Future<void> close(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('LoadErrorState: texto y Reintentar', (tester) async {
    var retries = 0;
    await open(
      tester,
      Scaffold(body: LoadErrorState(onRetry: () => retries++)),
    );
    expect(find.text(l10n.loadErrorTitle), findsOneWidget);
    await tester.tap(find.text(l10n.retry));
    expect(retries, 1);
    await close(tester);
  });

  final screens = <String, (Widget, String)>{
    'Inicio': (const DashboardScreen(), 'products'),
    'Inventario': (const InventoryScreen(), 'products'),
    'Categorías': (const CategoriesScreen(), 'categories'),
    'Caja': (const SalesScreen(), 'products'),
    'Packs': (const PacksScreen(), 'products'),
    'Ofertas': (const PromotionsScreen(), 'combos'),
    'Tickets': (const HistoryScreen(), 'sales'),
    'Historial de cambios': (const HistoryChangesScreen(), 'change_log'),
  };
  for (final MapEntry(key: name, value: (screen, table)) in screens.entries) {
    testWidgets('$name: error en la primera carga y reintento', (tester) async {
      await breakTable(tester, table);
      await open(tester, screen);
      expect(tester.takeException(), isNotNull);

      expect(find.byType(LoadErrorState), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('0,00'), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);

      // Sigue fallando: vuelve el mismo error
      await tester.tap(find.text(l10n.retry));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await settle(tester);
      expect(tester.takeException(), isNotNull);
      expect(find.byType(LoadErrorState), findsOneWidget);

      // Recuperada: la pantalla normal
      await repairTable(tester, table);
      await tester.tap(find.text(l10n.retry));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(LoadErrorState), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      if (name == 'Inicio') {
        expect(find.textContaining('12,00'), findsWidgets);
      }
      await close(tester);
    });
  }

  testWidgets('Inicio: si falla al refrescar conserva las cifras y avisa', (
    tester,
  ) async {
    await open(tester, const DashboardScreen());
    expect(find.textContaining('12,00'), findsWidgets);

    await breakTable(tester, 'products');
    await tester.drag(find.byType(ListView).first, const Offset(0, 400));
    await settle(tester);
    expect(tester.takeException(), isNotNull);
    expect(find.byType(LoadErrorState), findsNothing);
    expect(find.textContaining('12,00'), findsWidgets);
    expect(find.text(l10n.loadErrorReload), findsOneWidget);

    await repairTable(tester, 'products');
    await close(tester);
  });

  testWidgets('Caja: la venta se da por hecha si falla la recarga', (
    tester,
  ) async {
    // En horizontal el panel del carrito, con COBRAR, está siempre a la vista
    await open(tester, const SalesScreen(), size: const Size(3300, 2080));
    await tester.tap(find.text('Camiseta').first);
    await settle(tester);

    // La venta no lee `combos`; la recarga del catálogo sí
    await breakTable(tester, 'combos');
    await tester.tap(find.textContaining(l10n.checkout).first);
    await settle(tester);
    expect(tester.takeException(), isNotNull);

    final sales = await tester.runAsync(() => db.query('sales'));
    expect(sales, hasLength(2));
    expect(find.byType(LoadErrorState), findsNothing);
    expect(find.text('Camiseta'), findsWidgets);
    expect(find.text(l10n.loadErrorReload), findsOneWidget);
    expect(find.text(l10n.saleFailed), findsNothing);

    // Detrás, en cola, el aviso de venta registrada
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text(l10n.saleRegistered('2', '5,00', l10n.paymentCash)),
      findsOneWidget,
    );

    await repairTable(tester, 'combos');
    await close(tester);
  });
}
