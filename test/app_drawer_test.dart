import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/features/export/presentation/export_screen.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/app_drawer.dart';
import 'package:keepinventory/core/shared_widgets/app_side_rail.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// Solo para simular la apertura de enlaces; llega con url_launcher
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late Directory databaseDirectory;

  setUpAll(() async {
    databaseDirectory = await Directory.systemTemp.createTemp(
      'ki_app_drawer_test',
    );
    await databaseFactory.setDatabasesPath(databaseDirectory.path);
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
    // La pantalla de Documentos puede estar abriendo aún la BD en otro isolate
    // y Windows no deja borrarla: se reintenta, y si no, queda en temporales
    for (var i = 0; i < 10; i++) {
      try {
        await databaseDirectory.delete(recursive: true);
        break;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
  });

  testWidgets('unnamed submenu does not select Home and Home navigates there', (
    tester,
  ) async {
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Abrir submenú'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text(l10n.navDashboard), findsOneWidget);
    expect(find.byIcon(Icons.home), findsNothing);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);

    // Elegir otra sección da su tic (CORE-023)
    FeedbackService.debugEvents = [];
    addTearDown(() => FeedbackService.debugEvents = null);
    await tester.tap(find.text(l10n.navDashboard));
    await tester.pumpAndSettle();
    expect(FeedbackService.debugEvents, contains('select:haptic'));

    expect(find.text('Pantalla de inicio'), findsOneWidget);
    expect(find.text('Submenú'), findsNothing);
  });

  testWidgets('la cabecera no se mueve al desplazar el menú (CORE-012)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir submenú'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final title = find.text('KeepInventory');
    final before = tester.getTopLeft(title);
    final item = tester.getTopLeft(find.text(l10n.navInventory));
    await tester.drag(find.text(l10n.navInventory), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title), before);
    expect(
      tester.getTopLeft(find.text(l10n.navInventory)).dy,
      lessThan(item.dy),
    );
  });

  testWidgets(
    'footer with donate button stays pinned at the bottom on a tablet',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 2560);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      const locale = Locale('es');
      final l10n = await AppLocalizations.delegate.load(locale);

      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const _HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abrir submenú'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // El pie queda fijo abajo y en dos líneas: autoría con el enlace a la
      // política de privacidad y, debajo, código, Google Play, informar y donación
      final donate = find.text(l10n.drawerDonateShort);
      final privacy = find.text(l10n.drawerPrivacyShort);
      expect(donate, findsOneWidget);
      expect(privacy, findsOneWidget);
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getBottomLeft(donate).dy, greaterThan(screenHeight - 60));
      expect(
        tester.getBottomLeft(privacy).dy,
        lessThan(tester.getTopLeft(donate).dy),
      );
      // Compacto: menos de 100 dp de alto
      expect(tester.getTopLeft(privacy).dy, greaterThan(screenHeight - 100));
      expect(find.text(l10n.drawerMadeBy('Néstor')), findsOneWidget);
      expect(find.byTooltip(l10n.drawerSourceCode), findsOneWidget);
      expect(find.byTooltip(l10n.drawerDonate), findsOneWidget);
      expect(find.text(l10n.drawerPlayShort), findsOneWidget);

      // CORE-041: informar lleva a las incidencias de GitHub, no al correo
      final launcher = _FakeLauncher();
      final previous = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = previous);
      await tester.tap(find.text(l10n.drawerReportShort));
      await tester.pumpAndSettle();
      expect(launcher.urls, [
        'https://github.com/nesherben/KeepInventory/issues',
      ]);
    },
    // El pie no se compila en la versión de Play
    skip: AppFlavor.isPlayBuild,
  );
  testWidgets('CORE-019: en el móvil el pie del menú está siempre a la vista', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir submenú'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final privacy = find.text(l10n.drawerPrivacyShort);
    final before = tester.getRect(privacy);
    expect(before.bottom, lessThanOrEqualTo(800));
    // Y las últimas opciones se alcanzan desplazando, por encima del pie
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(privacy), before);
    expect(
      tester.getRect(find.text(l10n.navTutorial)).bottom,
      lessThan(before.top),
    );
  });

  testWidgets('CORE-012: la versión GitHub no tiene Ajustes ni sonidos', (
    tester,
  ) async {
    AppFlavor.debugStoreOverride = AppStore.github;
    addTearDown(() => AppFlavor.debugStoreOverride = null);
    tester.view.physicalSize = const Size(400, 923);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir submenú'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(l10n.navTutorial),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l10n.navSettings), findsNothing);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('CORE-012: Documentos se abre desde DATOS en móvil', (
    tester,
  ) async {
    AppFlavor.debugStoreOverride = AppStore.github;
    addTearDown(() => AppFlavor.debugStoreOverride = null);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routes: _documentsRoute,
        home: const _HomeScreen(),
      ),
    );
    await tester.tap(find.text('Abrir submenú'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.exportTitle));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text(l10n.exportTitle), findsOneWidget);
    // EXP-001: desde el menú es una página como sus hermanas, con ☰ y no un
    // modal que se cierra tirando hacia abajo
    expect(find.byType(BackButton), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    await tester.drag(find.text(l10n.exportTitle), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(find.text(l10n.exportTitle), findsOneWidget);
    // El gesto desde el borde izquierdo abre el menú lateral
    await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('EXP-001: desde el historial Documentos lleva flecha de atrás', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ExportScreen.open(context),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.exportTitle), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'CORE-012: el icono Documentos de la barra plegada abre Documentos',
    (tester) async {
      AppFlavor.debugStoreOverride = AppStore.github;
      addTearDown(() => AppFlavor.debugStoreOverride = null);
      tester.view.physicalSize = const Size(2560, 1600);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      PackageInfo.setMockInitialValues(
        appName: 'KeepInventory',
        packageName: 'test',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );
      AppPreferences.railExpanded.value = false;
      addTearDown(() => AppPreferences.railExpanded.value = false);
      const locale = Locale('es');
      final l10n = await AppLocalizations.delegate.load(locale);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: appNavigatorKey,
          navigatorObservers: [appRouteObserver],
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppShell(child: child!),
          routes: _documentsRoute,
          home: const _HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.exportTitle));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(find.text(l10n.exportTitle), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('CORE-012: en tablet apaisada el pie no tapa Documentos', (
    tester,
  ) async {
    AppFlavor.debugStoreOverride = AppStore.github;
    addTearDown(() => AppFlavor.debugStoreOverride = null);
    tester.view.physicalSize = const Size(2560, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    AppPreferences.railExpanded.value = true;
    addTearDown(() => AppPreferences.railExpanded.value = false);
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: appNavigatorKey,
        navigatorObservers: [appRouteObserver],
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppShell(child: child!),
        home: const _HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Con el pie fijo hay que desplazar un poco: Documentos queda entero por
    // encima y se puede pulsar
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.exportTitle).hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });


  testWidgets('CORE-012: orden y grupos del menú', (tester) async {
    AppFlavor.debugStoreOverride = AppStore.play;
    addTearDown(() => AppFlavor.debugStoreOverride = null);
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const locale = Locale('es');
    final l10n = await AppLocalizations.delegate.load(locale);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir submenú'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final order = [
      l10n.navDashboard,
      l10n.navSectionSell,
      l10n.navSales,
      l10n.navHistory,
      l10n.navSectionCatalog,
      l10n.navInventory,
      l10n.navPromotions,
      l10n.navPacks,
      l10n.navSectionData,
      l10n.exportTitle,
      l10n.navDataManagement,
      l10n.navHistoryChanges,
      l10n.navSectionApp,
      l10n.navTutorial,
    ];
    final tops = [
      for (final text in order) tester.getTopLeft(find.text(text)).dy,
    ];
    expect(tops, [...tops]..sort());
  });
}

/// Apunta los enlaces que se abren, sin salir de la prueba.
class _FakeLauncher extends UrlLauncherPlatform {
  final urls = <String>[];
  bool works = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    if (works) urls.add(url);
    return works;
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Inicio')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Pantalla de inicio'),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const _SubmenuScreen()),
            ),
            child: const Text('Abrir submenú'),
          ),
        ],
      ),
    ),
  );
}

class _SubmenuScreen extends StatelessWidget {
  const _SubmenuScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Submenú')),
    drawer: const AppDrawer(),
    body: const Center(child: Text('Submenú')),
  );
}

/// Documentos como ruta del menú, igual que en `main.dart`.
final _documentsRoute = <String, WidgetBuilder>{
  ExportScreen.routeName: (_) => const ExportScreen(fromMenu: true),
};
