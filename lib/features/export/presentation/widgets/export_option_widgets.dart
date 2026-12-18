import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../l10n/app_localizations_ext.dart';
import '../../../sync/presentation/widgets/settings_group.dart';

/// Opción de formato: tarjeta seleccionable con icono, nombre y para qué
/// sirve.
class ExportOptionCard extends StatelessWidget {
  const ExportOptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.recommended,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool recommended;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: AppCard(
        selected: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            IconBadge(icon, color: colors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      if (recommended)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            context.l10n.exportRecommended,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila desplegable (móvil): enseña la opción elegida con su icono y para qué
/// sirve, y al tocarla abre la lista de opciones, cada una con su explicación.
class ExportDropdownRow<T> extends StatelessWidget {
  const ExportDropdownRow({
    super.key,
    required this.tooltip,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String tooltip;
  final T value;

  /// (valor, icono, nombre, para qué sirve)
  final List<(T, IconData, String, String)> options;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final current = options.firstWhere((o) => o.$1 == value);
    return LayoutBuilder(
      builder: (context, box) => SettingsGroup(
        children: [
          PopupMenuButton<T>(
            enabled: onChanged != null,
            tooltip: tooltip,
            position: PopupMenuPosition.under,
            // La lista mide lo que la fila
            constraints: BoxConstraints.tightFor(width: box.maxWidth),
            onSelected: (v) => onChanged?.call(v),
            itemBuilder: (context) => [
              for (final (v, icon, title, hint) in options)
                PopupMenuItem<T>(
                  value: v,
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: Icon(icon, color: colors.primary),
                    title: Text(
                      title,
                      style: TextStyle(
                        fontWeight: v == value ? FontWeight.w700 : null,
                      ),
                    ),
                    subtitle: Text(hint),
                    trailing: v == value
                        ? Icon(Icons.check, color: colors.primary)
                        : null,
                  ),
                ),
            ],
            child: IgnorePointer(
              child: SettingsRow(
                icon: current.$2,
                title: current.$3,
                subtitle: current.$4,
                trailing: Icon(
                  Icons.unfold_more,
                  color: colors.onSurfaceVariant,
                ),
                onTap: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}
