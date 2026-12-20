import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

/// Versión nueva con sus notas. «Actualizar ahora» cierra la ventana y empieza
/// la descarga en segundo plano (CORE-011).
class UpdateAvailableDialog extends StatelessWidget {
  const UpdateAvailableDialog({
    super.key,
    required this.version,
    required this.notes,
    required this.onUpdate,
  });

  final String version;
  final String notes;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      icon: Icon(Icons.system_update, color: colors.primary, size: 32),
      title: Text(
        context.l10n.updateAvailableTitle(version),
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.updateAvailableBody,
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: AppSpacing.md),
          // Notas de la versión en un recuadro con su propio scroll
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 180),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: SingleChildScrollView(
              child: Text(
                notes,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.updateBackgroundHint,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.later),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(context);
            onUpdate();
          },
          icon: const Icon(Icons.download_rounded),
          label: Text(context.l10n.updateNow),
        ),
      ],
    );
  }
}
