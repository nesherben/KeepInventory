import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/app_preferences.dart';
import 'package:keepinventory/core/shared_widgets/app_side_rail.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget app() => MaterialApp(
    navigatorKey: appNavigatorKey,
    navigatorObservers: [appRouteObserver],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('es'),
    builder: (context, child) => AppShell(child: child!),
    initialRoute: '/sales',
    routes: {
      '/sales': (_) => const Scaffold(body: Text('pantalla caja')),
      '/inventory': (_) => const Scaffold(body: Text('pantalla inventario')),
      '/tutorial': (_) => const Scaffold(body: Text('pantalla tutorial')),
    },
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    appCurrentRoute.value = null;
    AppPreferences.railExpanded.value = false;
  });

  test('the rail only fits on tablets', () {
    expect(railFits(const Size(2560, 1600)), isTrue);
    expect(railFits(const Size(1200, 800)), isTrue);
    expect(railFits(const Size(412, 915)), isFalse);
    // Móvil en horizontal: ancho de sobra pero lado corto pequeño
    expect(railFits(const Size(900, 412)), isFalse);
  });

  testWidgets('tablet: the rail is visible to accessibility services', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    AppPreferences.railExpanded.value = true;
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    // La barrera modal de la pantalla no debe ocultar la barra lateral
    // Se lee con su subtítulo
    expect(
      find.bySemanticsLabel('Packs\nVarios productos en uno'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('pantalla caja'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('tablet: icons rail, expands, navigates and hides on tutorial', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('pantalla caja'), findsOneWidget);
    expect(find.byIcon(Icons.point_of_sale), findsOneWidget);
    // Plegada: solo iconos, sin nombres
    expect(find.text('Inventario'), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(AppPreferences.railExpanded.value, isTrue);
    expect(find.text('Inventario'), findsOneWidget);

    await tester.tap(find.text('Inventario'));
    await tester.pumpAndSettle();
    expect(find.text('pantalla inventario'), findsOneWidget);

    appNavigatorKey.currentState!.pushNamed('/tutorial');
    await tester.pumpAndSettle();
    expect(find.text('pantalla tutorial'), findsOneWidget);
    expect(find.text('Inventario'), findsNothing);
  });

  Widget drawerApp() => MaterialApp(
    navigatorKey: appNavigatorKey,
    navigatorObservers: [appRouteObserver],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('es'),
    builder: (context, child) => AppShell(child: child!),
    initialRoute: '/sales',
    routes: {
      '/sales': (context) => Scaffold(
        appBar: AppBar(title: const Text('Caja')),
        drawer: appDrawer(context),
      ),
    },
  );

  testWidgets('tablet: the classic menu (and its hamburger) is gone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(drawerApp());
    await tester.pumpAndSettle();
    // Solo está el botón de la barra lateral, no el ☰ de la barra superior
    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.byType(DrawerButton), findsNothing);
  });

  testWidgets('phone: the classic menu keeps its hamburger', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(drawerApp());
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('the rail comes back after the tutorial over an unnamed page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.point_of_sale), findsOneWidget);

    // Pantalla secundaria sin nombre (como Sincronización), y encima el tutorial
    appNavigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('pantalla secundaria')),
      ),
    );
    await tester.pumpAndSettle();
    appNavigatorKey.currentState!.pushNamed('/tutorial');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.point_of_sale), findsNothing);

    appNavigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('pantalla secundaria'), findsOneWidget);
    // La barra vuelve (antes se quedaba oculta)
    expect(find.byIcon(Icons.point_of_sale), findsOneWidget);
  });

  testWidgets('phone: no rail', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('pantalla caja'), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsNothing);
  });

  testWidgets('CORE-015: al desplegar, los botones se deslizan a su sitio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final packs = find.byIcon(Icons.card_giftcard_outlined);
    final page = find.byType(Scaffold);
    final from = tester.getCenter(packs);
    final toggle = tester.getCenter(find.byIcon(Icons.menu));
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    final half = tester.getCenter(packs);
    final pageHalf = tester.getRect(page);
    await tester.pumpAndSettle();
    final to = tester.getCenter(packs);

    expect(half.dy, greaterThan(from.dy));
    expect(half.dy, lessThan(to.dy));
    expect(tester.getCenter(find.byIcon(Icons.menu_open)), toggle);
    // La página acompaña a la barra sin dejar huecos a la derecha
    expect(pageHalf.left, greaterThan(73));
    expect(pageHalf.left, lessThan(305));
    expect(pageHalf.right, 1600);
    expect(tester.getRect(page).left, 305);
    expect(tester.getRect(page).right, 1600);

    // Y al plegar vuelven al mismo punto
    await tester.tap(find.byIcon(Icons.menu_open));
    await tester.pumpAndSettle();
    expect(tester.getCenter(packs), from);
  });

  testWidgets('CORE-019: en tablet apaisada el pie se ve y no tapa opciones', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.privacy_tip_outlined), findsNothing);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final footer = tester.getRect(find.byIcon(Icons.privacy_tip_outlined));
    expect(footer.bottom, lessThanOrEqualTo(800));
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byIcon(Icons.privacy_tip_outlined)), footer);
    expect(
      tester.getRect(find.byIcon(Icons.school_outlined)).bottom,
      lessThan(footer.top),
    );
  });

  testWidgets('CORE-015: con «quitar animaciones» se despliega al instante', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    await tester.pump();
    expect(tester.getRect(find.byType(Scaffold)).left, 305);
  });

  testWidgets('CORE-012: la sección actual se ve entera en el menú', (
    tester,
  ) async {
    // Tablet apaisada: con nombres, las últimas opciones no caben
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: appNavigatorKey,
        navigatorObservers: [appRouteObserver],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        builder: (context, child) => AppShell(child: child!),
        initialRoute: '/sales',
        routes: {
          for (final r in ['/sales', '/changes'])
            r: (_) => Scaffold(body: Text(r)),
        },
      ),
    );
    await tester.pumpAndSettle();

    void expectWhole(String label) {
      final tile = tester.getRect(
        find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
      );
      final list = tester.getRect(find.byType(CustomScrollView));
      expect(tile.top, greaterThanOrEqualTo(list.top));
      expect(tile.bottom, lessThanOrEqualTo(list.bottom));
    }

    // Al cambiar de pantalla con el menú plegado y desplegarlo después
    appNavigatorKey.currentState!.pushReplacementNamed('/changes');
    await tester.pumpAndSettle();
    AppPreferences.railExpanded.value = true;
    await tester.pumpAndSettle();
    expectWhole('Historial de cambios');

    // Y con el menú ya desplegado, en los dos sentidos
    appNavigatorKey.currentState!.pushReplacementNamed('/sales');
    await tester.pumpAndSettle();
    expectWhole('Caja (TPV)');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();
    appNavigatorKey.currentState!.pushReplacementNamed('/changes');
    await tester.pumpAndSettle();
    expectWhole('Historial de cambios');
  });
}
