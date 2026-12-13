import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/data/product_model.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/inventory/presentation/widgets/product_form_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// INV-013: precio y coste en una fila y «Guardar y otro»
void main() {
  late AppLocalizations l10n;
  late List<ProductModel> saved;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });
  setUp(() => saved = []);

  Future<void> open(
    WidgetTester tester, {
    Product? product,
    Size size = const Size(411, 900),
    double scale = 1,
    Future<void> Function()? onSave,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: ProductFormDialog(
                      productToEdit: product,
                      promotionsMap: const {},
                      onSave: (p, _) async {
                        await onSave?.call();
                        saved.add(p);
                      },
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

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  String text(WidgetTester tester, String label) => tester
      .widget<EditableText>(
        find.descendant(of: field(label), matching: find.byType(EditableText)),
      )
      .controller
      .text;

  Future<void> fill(WidgetTester tester, String name) async {
    await tester.enterText(field(l10n.productName), name);
    await tester.enterText(field(l10n.salePrice), '5');
    await tester.enterText(field(l10n.acquisitionCost), '2');
    await tester.enterText(field(l10n.unitsInStock), '10');
    await tester.pump();
  }

  Finder another() => find.text(l10n.saveAndAddAnother);

  testWidgets('guarda, vacía y deja el cursor en el nombre', (tester) async {
    await open(tester);
    await fill(tester, 'Taza');
    await tester.tap(another());
    await tester.pumpAndSettle();
    expect(saved.single.name, 'Taza');
    for (final label in [
      l10n.productName,
      l10n.salePrice,
      l10n.acquisitionCost,
      l10n.unitsInStock,
    ]) {
      expect(text(tester, label), '', reason: label);
    }
    expect(find.text(l10n.required), findsNothing);
    final name = tester.widget<EditableText>(
      find.descendant(
        of: field(l10n.productName),
        matching: find.byType(EditableText),
      ),
    );
    expect(name.focusNode.hasPrimaryFocus, isTrue);

    await fill(tester, 'Plato');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(saved.map((p) => p.name), ['Taza', 'Plato']);
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('tras guardar otro, atrás cierra sin preguntar', (tester) async {
    await open(tester);
    await fill(tester, 'Taza');
    await tester.tap(another());
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardChangesTitle), findsNothing);
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('con datos no válidos ni guarda ni vacía', (tester) async {
    await open(tester);
    await tester.enterText(field(l10n.productName), 'Taza');
    await tester.tap(another());
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(text(tester, l10n.productName), 'Taza');
    expect(find.text(l10n.required), findsNWidgets(3));
  });

  testWidgets('doble toque guarda una vez', (tester) async {
    final gate = Completer<void>();
    await open(tester, onSave: () => gate.future);
    await fill(tester, 'Taza');
    await tester.tap(another());
    await tester.tap(another());
    await tester.pump();
    await tester.tap(find.text(l10n.save));
    gate.complete();
    await tester.pumpAndSettle();
    expect(saved, hasLength(1));
  });

  testWidgets('si falla el guardado conserva lo escrito', (tester) async {
    final errors = <Object>[];
    await runZonedGuarded(() async {
      await open(tester, onSave: () async => throw StateError('bd'));
      await fill(tester, 'Taza');
      await tester.tap(another());
      await tester.pumpAndSettle();
    }, (e, _) => errors.add(e));
    final thrown = tester.takeException();
    expect(thrown != null || errors.isNotEmpty, isTrue);
    expect(text(tester, l10n.productName), 'Taza');
  });

  testWidgets('al editar no aparece', (tester) async {
    await open(
      tester,
      product: Product(id: 1, name: 'Taza', units: 4, price: 5, cost: 2),
    );
    expect(another(), findsNothing);
    expect(text(tester, l10n.unitsInStock), '4');
  });

  for (final size in const [Size(360, 740), Size(800, 1200), Size(1280, 800)]) {
    testWidgets('precio y coste en una fila a ${size.width} y letra al 130 %', (
      tester,
    ) async {
      await open(tester, size: size, scale: 1.3);
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final price = tester.getTopLeft(field(l10n.salePrice));
      final cost = tester.getTopLeft(field(l10n.acquisitionCost));
      expect(cost.dy, price.dy);
      expect(cost.dx, greaterThan(price.dx));
      expect(
        tester
            .getRect(another())
            .overlaps(tester.getRect(find.text(l10n.save))),
        isFalse,
      );
    });
  }
}
