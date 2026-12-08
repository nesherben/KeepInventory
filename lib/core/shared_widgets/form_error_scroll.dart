import 'package:flutter/material.dart';

import '../services/feedback_service.dart';

/// Marca un error que no es de un campo (p. ej. «Añade al menos 1 producto»
/// bajo una lista) para que [scrollToFirstFormError] también lo encuentre.
class FormErrorAnchor extends StatelessWidget {
  const FormErrorAnchor({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Tras un guardado fallido (CORE-013): desplaza el formulario hasta el
/// primer error, en el orden en que aparecen (campos con error o
/// [FormErrorAnchor]), para que se vea aunque esté fuera de pantalla, y si
/// es un campo de texto lo enfoca para escribir en él. Suena el aviso de
/// error. Espera al siguiente frame, cuando los errores ya están pintados.
void scrollToFirstFormError(GlobalKey<FormState> formKey) {
  FeedbackService.error();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final root = formKey.currentContext;
    if (root == null || !root.mounted) return;
    Element? first;
    void visit(Element e) {
      if (first != null) return;
      final widget = e.widget;
      if (widget is FormErrorAnchor ||
          (e is StatefulElement &&
              e.state is FormFieldState &&
              (e.state as FormFieldState).hasError)) {
        first = e;
        return;
      }
      e.visitChildren(visit);
    }

    (root as Element).visitChildren(visit);
    final target = first;
    if (target == null) return;
    final animate = !MediaQuery.disableAnimationsOf(root);
    Scrollable.ensureVisible(
      target,
      // Un poco por debajo del borde: se ve también la etiqueta del campo
      alignment: 0.2,
      duration: animate ? const Duration(milliseconds: 300) : Duration.zero,
      curve: Curves.easeOutCubic,
    );
    // Los errores de lista (FormErrorAnchor) no tienen dónde escribir
    if (target.widget is! FormErrorAnchor) _editableIn(target)?.requestFocus();
  });
}

/// Primer campo de texto editable dentro de [root], o null (p. ej. un
/// desplegable).
FocusNode? _editableIn(Element root) {
  FocusNode? found;
  void visit(Element e) {
    if (found != null) return;
    final widget = e.widget;
    if (widget is EditableText && !widget.readOnly) {
      found = widget.focusNode;
      return;
    }
    e.visitChildren(visit);
  }

  visit(root);
  return found;
}
