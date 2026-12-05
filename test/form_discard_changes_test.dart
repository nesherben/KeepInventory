import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/inventory/presentation/widgets/product_form_dialog.dart';
import 'package:keepinventory/features/promotions/domain/combo.dart';
import 'package:keepinventory/features/promotions/presentation/combo_form_screen.dart';
import 'package:keepinventory/features/promotions/presentation/promotion_form_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

/// CORE-021: producto, combo y promoción preguntan antes de descartar cambios
/// al salir con atrás; sin cambios o al guardar, cierran sin preguntar.
void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  /// Abre [form] en una ruta propia sobre una pantalla base.
  Future<void> open(WidgetTester tester, Widget form) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 1400);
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
                MaterialPageRoute<void>(builder: (_) => Scaffold(body: form)),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsNothing);
  }

  /// Botón atrás del sistema (maybePop, como deslizar o tocar fuera).
  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  bool asked() => find.text(l10n.discardChangesTitle).evaluate().isNotEmpty;
  bool closed() => find.text('abrir').evaluate().isNotEmpty;

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  group('producto', () {
    final product = Product(
      id: 1,
      name: 'Camiseta',
      units: 4,
      price: 12,
      cost: 5,
    );

    Widget form({Future<void> Function()? onSave}) => ProductFormDialog(
      productToEdit: product,
      promotionsMap: const {},
      onSave: (_, _) async => onSave?.call(),
    );

    testWidgets('atrás sin cambios cierra', (tester) async {
      await open(tester, form());
      await pressBack(tester);
      expect(asked(), isFalse);
      expect(closed(), isTrue);
    });

    testWidgets('atrás con un cambio pregunta', (tester) async {
      await open(tester, form());
      await tester.enterText(field(l10n.unitsInStock), '9');
      await pressBack(tester);
      expect(asked(), isTrue);
    });

    testWidgets('escribir y volver al valor original no pregunta', (
      tester,
    ) async {
      await open(tester, form());
      await tester.enterText(field(l10n.productName), 'Camiseta roja');
      await tester.enterText(field(l10n.productName), 'Camiseta');
      await pressBack(tester);
      expect(asked(), isFalse);
      expect(closed(), isTrue);
    });

    testWidgets('guardar no pregunta', (tester) async {
      var saved = false;
      await open(tester, form(onSave: () async => saved = true));
      await tester.enterText(field(l10n.productName), 'Camiseta roja');
      await tester.tap(find.text(l10n.update));
      await tester.pumpAndSettle();
      expect(saved, isTrue);
      expect(asked(), isFalse);
      expect(closed(), isTrue);
    });
  });

  group('combo', () {
    final products = [
      Product(id: 1, name: 'Taza', units: 5, price: 6, cost: 2),
      Product(id: 2, name: 'Llavero', units: 5, price: 3, cost: 1),
    ];
    const combo = Combo(
      id: 3,
      name: 'Taza + llavero',
      price: 8,
      slots: [
        ComboSlot(name: 'Taza', productIds: [1]),
        ComboSlot(name: 'Llavero', productIds: [2]),
      ],
    );

    Widget form() => ComboFormScreen(
      combo: combo,
      products: products,
      otherCombos: const [],
    );

    testWidgets('atrás sin cambios cierra', (tester) async {
      await open(tester, form());
      await pressBack(tester);
      expect(asked(), isFalse);
      expect(closed(), isTrue);
    });

    testWidgets('atrás con un cambio pregunta', (tester) async {
      await open(tester, form());
      await tester.enterText(field(l10n.comboPriceLabel), '7');
      await pressBack(tester);
      expect(asked(), isTrue);
    });
  });

  group('promoción', () {
    Widget form({Future<void> Function()? onSave}) =>
        PromotionFormDialog(onSave: (_) async => onSave?.call());

    TextEditingController nameController(WidgetTester tester) =>
        tester.widget<TextFormField>(field(l10n.offerName)).controller!;

    testWidgets('nueva sin tocar: atrás cierra', (tester) async {
      await open(tester, form());
      await pressBack(tester);
      expect(asked(), isFalse);
      expect(closed(), isTrue);
    });

    testWidgets('cambiar el valor pregunta (el nombre se rellena solo)', (
      tester,
    ) async {
      await open(tester, form());
      await tester.enterText(field(l10n.bundleTotalPrice), '10');
      await tester.pump();
      expect(nameController(tester).text, isNotEmpty);
      await pressBack(tester);
      expect(asked(), isTrue);
    });

    testWidgets('volver al valor original no pregunta: el nombre automático '
        'no cuenta como cambio', (tester) async {
      await open(tester, form());
      final value = field(l10n.bundleTotalPrice);
      await tester.enterText(value, '10');
      await tester.pump();
      expect(nameController(tester).text, isNotEmpty);
      await tester.enterText(value, '');
      await tester.pump();
      expect(nameController(tester).text, isEmpty);
      await pressBack(tester);
      expect(asked(), isFalse);
      expect(closed(), isTrue);
    });

    testWidgets('guardar no pregunta', (tester) async {
      var saved = false;
      await open(tester, form(onSave: () async => saved = true));
      await tester.enterText(field(l10n.bundleTotalPrice), '10');
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();
      expect(saved, isTrue);
      expect(asked(), isFalse);
      expect(closed(), isTrue);
    });
  });
}
