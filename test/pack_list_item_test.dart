import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/features/inventory/domain/product.dart';
import 'package:keepinventory/features/packs/domain/pack.dart';
import 'package:keepinventory/features/packs/presentation/widgets/pack_list_item.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// PACK-010: editar y eliminar en el menú ⋮, sin desplegar la tarjeta
void main() {
  for (final stock in [1, 2]) {
    testWidgets('menú, contenido y + con $stock en stock', (tester) async {
      tester.view.physicalSize = const Size(360, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final done = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PackListItem(
              pack: Pack(
                id: 1,
                name: 'Regalo',
                price: 12345.67,
                units: 128,
                items: [
                  PackItem(productId: 1, quantity: 2, productName: 'Taza'),
                ],
              ),
              onEdit: (_) => done.add('editar'),
              onDelete: (_) => done.add('eliminar'),
              onQuickAdjust: (_, delta) => done.add('$delta'),
              products: {
                1: Product(
                  id: 1,
                  name: 'Taza',
                  units: stock,
                  price: 5,
                  cost: 2,
                ),
              },
            ),
          ),
        ),
      );
      for (final (label, result) in [
        ('Editar', 'editar'),
        ('Eliminar', 'eliminar'),
      ]) {
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(done.last, result);
      }
      expect(find.byType(Divider), findsNothing);
      await tester.tap(find.byIcon(Icons.add));
      expect(done.last, '1');
      // Sin stock para otro, + casi transparente (al pulsarlo se dice qué falta)
      expect(
        tester.widget<Icon>(find.byIcon(Icons.add)).color!.a,
        stock < 2 ? closeTo(kLimitButtonOpacity, 0.01) : 1,
      );
      expect(tester.widget<Icon>(find.byIcon(Icons.remove)).color!.a, 1);

      // PACK-007: solo el número; «Ver productos» enseña y oculta el contenido
      expect(find.text('128'), findsOneWidget);
      expect(find.text('Taza'), findsNothing);
      final events = done.length;
      await tester.tap(find.text('Ver productos'));
      await tester.pumpAndSettle();
      expect(done.length, events, reason: 'desplegar no abre el editor');
      expect(find.text('Taza'), findsOneWidget);
      expect(find.text('2 ×'), findsOneWidget);
      expect(
        find.text(
          stock < 2 ? 'No te da para hacer otro' : 'Te da para hacer 1 más',
        ),
        findsOneWidget,
      );
      // Tocar los productos edita; tocar arriba pliega
      await tester.tap(find.text('Taza'));
      await tester.pumpAndSettle();
      expect(done.last, 'editar');
      expect(done.length, events + 1);
      await tester.tap(find.text('Regalo'));
      await tester.pumpAndSettle();
      expect(find.text('Taza'), findsNothing);
      expect(done.length, events + 1);
    });
  }
}
