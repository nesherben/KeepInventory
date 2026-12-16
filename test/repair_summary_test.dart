import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/backup_repair_service.dart';
import 'package:keepinventory/features/sync/presentation/backup_restore_flow.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

// BKP-019: resumen de lo recuperado antes de restaurarlo
void main() {
  Future<bool?> openSummary(WidgetTester tester, RepairResult result) async {
    bool? answer;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                answer = await showRepairSummary(context, result),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return answer;
  }

  testWidgets('dice lo recuperado frente a lo esperado y lo descartado', (
    tester,
  ) async {
    final result = RepairResult.forTest(
      products: 23,
      expectedProducts: 25,
      sales: 140,
      expectedSales: 143,
      discarded: 4,
    );
    addTearDown(result.dispose);
    await openSummary(tester, result);

    expect(
      find.text('Productos: 23 de 25 · Ventas: 140 de 143'),
      findsOneWidget,
    );
    expect(find.textContaining('Se han descartado 4 filas'), findsOneWidget);

    await tester.tap(find.text('Restaurar lo recuperado'));
    await tester.pumpAndSettle();
    expect(find.text('Esto es lo que se ha recuperado'), findsNothing);
  });

  testWidgets('sin recuento de la copia solo dice lo recuperado', (
    tester,
  ) async {
    final result = RepairResult.forTest(products: 3, sales: 9);
    addTearDown(result.dispose);
    await openSummary(tester, result);

    expect(find.text('Productos: 3 · Ventas: 9'), findsOneWidget);
    expect(find.textContaining('descartado'), findsNothing);
  });
}
