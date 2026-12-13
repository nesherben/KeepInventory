import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/packs/presentation/widgets/pack_form_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('pack form renders in portrait and landscape', (tester) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    Future<void> pumpForm() {
      return tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: PackFormDialog(
                availableProducts: const [],
                onSave: (_) async {},
              ),
            ),
          ),
        ),
      );
    }

    tester.view.physicalSize = const Size(800, 600);
    await pumpForm();
    expect(find.text(localizations.packName), findsOneWidget);
    expect(
      find.text(localizations.packComponents.toUpperCase()),
      findsOneWidget,
    );

    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    expect(find.text(localizations.packName), findsOneWidget);
    expect(
      find.text(localizations.packComponents.toUpperCase()),
      findsOneWidget,
    );

    tester.view.physicalSize = const Size(400, 500);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text(localizations.packComponents.toUpperCase()),
      findsOneWidget,
    );
  });

  group('salir con cambios sin guardar (PACK-008 / CORE-021)', () {
    late AppLocalizations l10n;
    final product = Product(
      id: 1,
      name: 'Camiseta',
      units: 10,
      price: 5,
      cost: 2,
    );
    final pack = Pack(
      id: 7,
      name: 'Lote',
      price: 10,
      units: 1,
      items: [PackItem(productId: 1, productName: 'Camiseta', quantity: 2)],
    );

    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('es'));
    });

    Future<void> openEdit(WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: PackFormDialog(
                        existingPack: pack,
                        availableProducts: [product],
                        onSave: (_) async {},
                      ),
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    Future<void> pressBack(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    testWidgets('escribir y volver al valor original no pregunta', (
      tester,
    ) async {
      await openEdit(tester);
      final name = find.widgetWithText(TextFormField, l10n.packName);
      await tester.enterText(name, 'Lote grande');
      await tester.enterText(name, 'Lote');
      await pressBack(tester);
      expect(find.text(l10n.discardChangesTitle), findsNothing);
      expect(find.text(l10n.editPackTitle), findsNothing);
    });

    testWidgets('cambiar un componente sí pregunta', (tester) async {
      await openEdit(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(QuantityStepper),
          matching: find.byIcon(Icons.add),
        ),
      );
      await tester.pump();
      await pressBack(tester);
      expect(find.text(l10n.discardChangesTitle), findsOneWidget);
    });

    testWidgets('cambiar el nombre pregunta', (tester) async {
      await openEdit(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.packName),
        'Lote grande',
      );
      await pressBack(tester);
      expect(find.text(l10n.discardChangesTitle), findsOneWidget);
    });
  });
}
