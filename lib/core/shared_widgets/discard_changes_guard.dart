import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';
import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

/// Pregunta «¿Descartar cambios?» al salir de un formulario con cambios sin
/// guardar por atrás, deslizando el panel o tocando fuera (CORE-021).
///
/// Cancelar, la X del panel lateral y Guardar cierran con `Navigator.pop`,
/// que no pasa por aquí: Cancelar descarta sin preguntar y Guardar ya guardó.
///
/// [hasChanges] se consulta solo al intentar salir, así el formulario no tiene
/// que redibujarse en cada pulsación para mantenerlo al día.
class DiscardChangesGuard extends StatelessWidget {
  const DiscardChangesGuard({
    super.key,
    required this.hasChanges,
    required this.child,
  });

  /// true si el estado actual difiere del que tenía al abrirse.
  final bool Function() hasChanges;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (!hasChanges() || await confirmDiscardChanges(context)) {
          navigator.pop();
        }
      },
      child: child,
    );
  }
}

/// Diálogo «¿Descartar cambios?». Devuelve true si se elige descartar.
Future<bool> confirmDiscardChanges(BuildContext context) async {
  final discard = await showAppDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.discardChangesTitle),
      content: Text(dialogContext.l10n.discardChangesBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(dialogContext.l10n.discardChangesStay),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(dialogContext.l10n.discardChangesLeave),
        ),
      ],
    ),
  );
  return discard ?? false;
}
