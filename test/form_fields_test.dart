import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/form_fields.dart';
import 'package:keepinventory/core/shared_widgets/select_all_on_focus.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/packs/presentation/widgets/pack_form_dialog.dart';
import 'package:keepinventory/features/promotions/presentation/promotion_form_dialog.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// CORE-031: símbolo siempre visible y unidades con − y +
void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 1200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  String text(WidgetTester tester, Finder within) => tester
      .widget<EditableText>(
        find.descendant(of: within, matching: find.byType(EditableText)),
      )
      .controller
      .text;

  final units = find.byType(UnitsFormField);
  Finder button(IconData icon) =>
      find.descendant(of: units, matching: find.byIcon(icon));

  Future<void> press(WidgetTester tester, IconData icon) async {
    await tester.tap(button(icon));
    await tester.pumpAndSettle();
  }

  testWidgets('el símbolo se ve vacío y sin foco', (tester) async {
    await pump(
      tester,
      TextField(
        decoration: const InputDecoration(labelText: 'Precio').withSymbol('€'),
      ),
    );
    expect(find.text('€').hitTestable(), findsOneWidget);
  });

  group('UnitsFormField', () {
    late List<String> changes;

    Future<void> field(
      WidgetTester tester, {
      String initial = '',
      int min = 0,
      int? max,
    }) async {
      changes = [];
      await pump(
        tester,
        SelectAllOnFocus(
          child: UnitsFormField(
            label: 'Unidades',
            initialValue: initial,
            min: min,
            max: max,
            onChanged: changes.add,
          ),
        ),
      );
    }

    testWidgets('+ desde vacío pone 1; − vuelve a 0 y ahí se queda', (
      tester,
    ) async {
      await field(tester);
      await press(tester, Icons.remove);
      expect(text(tester, units), '');
      await press(tester, Icons.add);
      expect(text(tester, units), '1');
      await press(tester, Icons.remove);
      await press(tester, Icons.remove);
      expect(text(tester, units), '0');
      expect(changes, ['1', '0']);
    });

    testWidgets('− a la izquierda, número centrado y + a la derecha', (
      tester,
    ) async {
      await field(tester, initial: '14');
      final box = tester.getCenter(units).dx;
      final number = tester.getCenter(find.byType(EditableText)).dx;
      final minus = tester.getCenter(find.byIcon(Icons.remove)).dx;
      final plus = tester.getCenter(find.byIcon(Icons.add)).dx;
      expect(number, closeTo(box, 1));
      expect(number - minus, closeTo(plus - number, 1));
      expect(minus, lessThan(number));
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).textAlign,
        TextAlign.center,
      );
    });

    testWidgets('respeta el mínimo 1', (tester) async {
      await field(tester, initial: '1', min: 1);
      await press(tester, Icons.remove);
      expect(text(tester, units), '1');
      expect(changes, isEmpty);
    });

    testWidgets('con máximo, + se para ahí y − sigue bajando', (tester) async {
      await field(tester, initial: '4', max: 5);
      await press(tester, Icons.add);
      await press(tester, Icons.add);
      expect(text(tester, units), '5');
      await tester.enterText(units, '9');
      await press(tester, Icons.add);
      expect(text(tester, units), '9');
      await press(tester, Icons.remove);
      expect(text(tester, units), '8');
    });

    testWidgets('no pasa del máximo ni toca un texto no válido', (
      tester,
    ) async {
      await field(tester, initial: '${AppNumbers.maxInteger}');
      await press(tester, Icons.add);
      expect(text(tester, units), '${AppNumbers.maxInteger}');
      await tester.enterText(units, '2.5');
      await press(tester, Icons.add);
      await press(tester, Icons.remove);
      expect(text(tester, units), '2.5');
    });

    testWidgets('los botones no abren el teclado y tienen nombre', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await field(tester, initial: '3');
      await press(tester, Icons.add);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(
        find.bySemanticsLabel(RegExp('${l10n.increaseOneTooltip}, Unidades')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('con el campo enfocado, + suma sobre lo escrito', (
      tester,
    ) async {
      await field(tester);
      await tester.tap(find.byType(EditableText));
      await tester.enterText(units, '12');
      await press(tester, Icons.add);
      expect(text(tester, units), '13');
    });
  });

  testWidgets('pack: + recalcula lo necesario de cada componente', (
    tester,
  ) async {
    await pump(
      tester,
      PackFormDialog(
        existingPack: Pack(
          id: 1,
          name: 'Lote',
          price: 10,
          units: 1,
          items: [PackItem(productId: 1, productName: 'Taza', quantity: 2)],
        ),
        availableProducts: [
          Product(id: 1, name: 'Taza', units: 10, price: 5, cost: 2),
        ],
        onSave: (_) async {},
      ),
    );
    Set<String> texts() => tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .toSet();
    final before = texts();
    await press(tester, Icons.add);
    expect(text(tester, units), '2');
    expect(texts().difference(before), isNotEmpty);
  });

  testWidgets('promoción: + actualiza el nombre y no se repite el %', (
    tester,
  ) async {
    await pump(tester, PromotionFormDialog(onSave: (_) async {}));
    expect(find.text('Descuento'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.bundleTotalPrice),
      '12',
    );
    await tester.pump();
    await press(tester, Icons.add);
    final name = tester
        .widget<TextFormField>(
          find.widgetWithText(TextFormField, l10n.offerName),
        )
        .controller!
        .text;
    expect(name, l10n.promotionAutoNameBundle(4, '12,00'));
  });
}
