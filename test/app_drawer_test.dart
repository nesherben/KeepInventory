import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/app_drawer.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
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

      // El pie queda fijo abajo: código, Google Play y donación en fila y,
      // debajo, el enlace a la política de privacidad
      final donate = find.text(l10n.drawerDonateShort);
      final privacy = find.text(l10n.navPrivacyPolicy);
      expect(donate, findsOneWidget);
      expect(privacy, findsOneWidget);
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getBottomLeft(privacy).dy, greaterThan(screenHeight - 60));
      expect(
        tester.getBottomLeft(donate).dy,
        lessThan(tester.getTopLeft(privacy).dy),
      );
      expect(find.text(l10n.drawerMadeBy('Néstor')), findsOneWidget);
      expect(find.byTooltip(l10n.drawerSourceCode), findsOneWidget);
      expect(find.byTooltip(l10n.drawerDonate), findsOneWidget);
      expect(find.text(l10n.drawerPlayShort), findsOneWidget);
    },
  );
  testWidgets('CORE-012: la versión GitHub no tiene Ajustes ni sonidos', (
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
