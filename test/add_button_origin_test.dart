import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/app_version.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/origin_transition.dart';
import 'package:keepinventory/features/inventory/presentation/categories_screen.dart';
import 'package:keepinventory/features/inventory/presentation/inventory_screen.dart';
import 'package:keepinventory/features/packs/presentation/packs_screen.dart';
import 'package:keepinventory/features/promotions/presentation/promotions_screen.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// CORE-027 en las pantallas reales: el «+» crece hasta ser su formulario
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  AppVersion.currentForTesting = '0.0.0-test';

  late Directory tempDir;
  late Database db;
  late AppLocalizations l10n;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('add_button_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    db = await DatabaseHelper.instance.database;
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppFlavor.debugStoreOverride = AppStore.play;
    FeedbackService.debugEvents = [];
    await db.delete('products');
    await db.insert('products', {
      'name': 'Camiseta',
      'units': 10,
      'price': 5.0,
      'cost': 1.0,
    });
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

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2400);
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

  Future<void> close(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  final button = find.byWidgetPredicate((w) => w is FloatingActionButton);

  Future<void> expectGrowsFromButton(WidgetTester tester) async {
    final key = tester.widget(button).key;
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final reveal = tester.widget<OriginReveal>(find.byType(OriginReveal));
    expect(reveal.origin, same(key));
    await settle(tester);
    expect(find.byType(TextField), findsWidgets);
    expect(tester.takeException(), isNull);
  }

  final screens = <String, (Widget, String?)>{
    'Inventario': (const InventoryScreen(), null),
    'Categorías': (const CategoriesScreen(), null),
    'Packs': (const PacksScreen(), null),
    'Promociones': (const PromotionsScreen(), null),
    'Combos': (const PromotionsScreen(), 'combos'),
  };
  for (final MapEntry(key: name, value: (screen, tab)) in screens.entries) {
    testWidgets('$name: el formulario nace del «+»', (tester) async {
      await open(tester, screen);
      if (tab != null) {
        await tester.tap(find.text(l10n.combosTab));
        await settle(tester);
      }
      await expectGrowsFromButton(tester);
      await close(tester);
    });
  }

  testWidgets('Packs sin productos: solo el aviso, sin animación', (
    tester,
  ) async {
    await tester.runAsync(() => db.delete('products'));
    await open(tester, const PacksScreen());
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(OriginReveal), findsNothing);
    await settle(tester);
    expect(find.text(l10n.packNeedProducts), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    await close(tester);
  });
}
