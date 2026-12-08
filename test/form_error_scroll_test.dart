import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/form_error_scroll.dart';

void main() {
  Future<GlobalKey<FormState>> pumpForm(
    WidgetTester tester, {
    required bool fieldError,
    required bool listError,
  }) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: key,
            // Como los formularios reales: todo el contenido construido
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < 20; i++)
                    TextFormField(
                      key: ValueKey('f$i'),
                      validator: (_) => fieldError && i == 15 ? 'Error' : null,
                    ),
                  for (var i = 0; i < 10; i++) const SizedBox(height: 60),
                  if (listError)
                    const FormErrorAnchor(
                      key: ValueKey('anchor'),
                      child: Text('Añade al menos 1 producto'),
                    ),
                  const SizedBox(height: 400),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return key;
  }

  testWidgets('se desplaza hasta el primer campo con error', (tester) async {
    final key = await pumpForm(tester, fieldError: true, listError: true);
    expect(find.byKey(const ValueKey('f15')).hitTestable(), findsNothing);
    key.currentState!.validate();
    scrollToFirstFormError(key);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f15')).hitTestable(), findsOneWidget);
  });

  testWidgets('enfoca el campo con error y suena el aviso de error', (
    tester,
  ) async {
    FeedbackService.debugEvents = [];
    addTearDown(() => FeedbackService.debugEvents = null);
    final key = await pumpForm(tester, fieldError: true, listError: true);
    key.currentState!.validate();
    scrollToFirstFormError(key);
    await tester.pumpAndSettle();
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('f15')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
    expect(FeedbackService.debugEvents, contains('error:haptic'));
  });

  testWidgets('también hasta un error de lista (FormErrorAnchor)', (
    tester,
  ) async {
    final key = await pumpForm(tester, fieldError: false, listError: true);
    scrollToFirstFormError(key);
    await tester.pumpAndSettle();
    expect(
      find.text('Añade al menos 1 producto').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('sin errores no se mueve', (tester) async {
    final key = await pumpForm(tester, fieldError: false, listError: false);
    key.currentState!.validate();
    scrollToFirstFormError(key);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f0')).hitTestable(), findsOneWidget);
  });
}
