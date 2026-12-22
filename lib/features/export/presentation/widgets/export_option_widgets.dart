import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/pull_to_close.dart' show showAppSheet;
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

/// Fila selectora (móvil): enseña la opción elegida con su icono y para qué
/// sirve, y al tocarla abre una hoja con las opciones, cada una con su
/// explicación, igual que la hoja del periodo (EXP-001). Una hoja y no un
/// menú: así nunca queda a medias sobre el resumen y el botón fijos.
class ExportDropdownRow<T> extends StatelessWidget {
  const ExportDropdownRow({
    super.key,
    required this.tooltip,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  /// Título de la hoja y nombre accesible de la fila.
  final String tooltip;
  final T value;

  /// (valor, icono, nombre, para qué sirve)
  final List<(T, IconData, String, String)> options;
  final ValueChanged<T>? onChanged;

  Future<void> _pick(BuildContext context) async {
    final chosen = await showAppSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _OptionsSheet<T>(title: tooltip, value: value, options: options),
    );
    if (chosen != null && chosen != value) onChanged?.call(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final current = options.firstWhere((o) => o.$1 == value);
    return Semantics(
      button: true,
      label: tooltip,
      child: SettingsGroup(
        children: [
          SettingsRow(
            icon: current.$2,
            title: current.$3,
            subtitle: current.$4,
            trailing: Icon(Icons.unfold_more, color: colors.onSurfaceVariant),
            onTap: onChanged == null ? null : () => _pick(context),
          ),
        ],
      ),
    );
  }
}

/// Hoja con las opciones del selector, con márgenes como la del periodo.
class _OptionsSheet<T> extends StatelessWidget {
  const _OptionsSheet({
    required this.title,
    required this.value,
    required this.options,
  });

  final String title;
  final T value;
  final List<(T, IconData, String, String)> options;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                children: [
                  for (final (v, icon, name, hint) in options)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.xs,
                      ),
                      leading: Icon(
                        icon,
                        color: v == value ? colors.primary : null,
                      ),
                      title: Text(
                        name,
                        style: TextStyle(
                          fontWeight: v == value ? FontWeight.w700 : null,
                        ),
                      ),
                      subtitle: Text(hint),
                      selected: v == value,
                      trailing: v == value
                          ? Icon(Icons.check, color: colors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, v),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Título de grupo con el mismo aire que Copias y Ajustes (`DataSectionLabel`):
/// un poco de margen a los lados y separado de las filas que agrupa.
class ExportGroupLabel extends StatelessWidget {
  const ExportGroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => SectionLabel(
    text,
    padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.sm),
  );
}
