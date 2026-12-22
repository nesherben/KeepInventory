import 'package:flutter/material.dart';
import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

/// Pide permiso antes de quitar descuentos o el total acordado (SALES).
Future<bool> confirmCartChange(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  // Un segundo toque durante la animación de cierre cerraría Ventas
  var answered = false;
  void answer(BuildContext dialogContext, bool value) {
    if (answered) return;
    answered = true;
    Navigator.pop(dialogContext, value);
  }

  final ok = await showAppDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => answer(dialogContext, false),
          child: Text(dialogContext.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => answer(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}
