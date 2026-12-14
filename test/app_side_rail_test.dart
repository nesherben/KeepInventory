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
}
