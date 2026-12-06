import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/config/app_flavor.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/app_alerts.dart';

// CORE-023: los avisos suenan según su tipo
void main() {
  setUp(() {
    FeedbackService.debugEvents = [];
    AppFlavor.debugStoreOverride = AppStore.play;
  });
  tearDown(() {
    FeedbackService.debugEvents = null;
    AppFlavor.debugStoreOverride = null;
  });

  testWidgets('éxito → guardar, error → error, none → nada', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    AppAlerts.showSuccess(ctx, 'ok');
    AppAlerts.showError(ctx, 'mal');
    AppAlerts.showSuccess(ctx, 'venta', sound: AlertSound.none);
    expect(FeedbackService.debugEvents, [
      'save:haptic',
      'save:sound',
      'error:haptic',
      'error:sound',
    ]);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });
}
