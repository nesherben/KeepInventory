import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_back_scope.dart';
import 'package:keepinventory/features/sales/presentation/cart_session.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  var selecting = false;

  Widget app(String initialRoute) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    initialRoute: initialRoute,
    onGenerateInitialRoutes: (route) => [
      MaterialPageRoute(
        settings: RouteSettings(name: route),
        builder: (_) => route == '/'
            ? const AppBackScope(isHome: true, child: Text('Inicio'))
            : AppBackScope(
                onBack: () {
                  if (!selecting) return false;
                  selecting = false;
                  return true;
                },
                child: const Scaffold(
                  drawer: Drawer(child: Text('Menú')),
                  body: Text('Sección'),
                ),
              ),
      ),
    ],
    routes: {
      '/': (_) => const AppBackScope(isHome: true, child: Text('Inicio')),
    },
  );

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  setUp(() {
    selecting = false;
    CartSession.instance.clear();
  });

  testWidgets('en una sección vuelve a Inicio', (tester) async {
    await tester.pumpWidget(app('/seccion'));
    await back(tester);
    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('antes cierra el menú y la selección', (tester) async {
    await tester.pumpWidget(app('/seccion'));
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();

    await back(tester);
    expect(find.text('Menú'), findsNothing);
    expect(find.text('Sección'), findsOneWidget);

    selecting = true;
    await back(tester);
    expect(selecting, isFalse);
    expect(find.text('Sección'), findsOneWidget);
  });

  testWidgets('en Inicio pide confirmación', (tester) async {
    await tester.pumpWidget(app('/'));
    await back(tester);
    expect(find.text('¿Salir de la app?'), findsOneWidget);

    await tester.tap(find.text('Seguir aquí'));
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('¿Salir de la app?'), findsNothing);
  });

  testWidgets('con carrito avisa de que se perderá', (tester) async {
    CartSession.instance.products = {1: 2};
    await tester.pumpWidget(app('/'));
    await back(tester);
    expect(find.text('¿Salir sin cobrar?'), findsOneWidget);
  });
}
