import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/shared_widgets/app_alerts.dart';
import 'package:keepinventory/core/shared_widgets/app_side_rail.dart';

void main() {
  testWidgets('un aviso desde el navegador se ve en cualquier pantalla', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(navigatorKey: appNavigatorKey, home: const Scaffold()),
    );
    AppAlerts.showInfo(appNavigatorKey.currentContext!, 'Descargada');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Descargada'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
