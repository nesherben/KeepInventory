import 'package:flutter/material.dart';

import 'app_ui.dart';

/// Opción de un menú desplegable para elegir entre varias (categoría, orden,
/// fechas…): la elegida va en una píldora del color de la app, con ✓ o con
/// [selectedIcon]. Todas las que eligen un valor usan esta, para que los menús
/// sean iguales; el marco redondeado sale del tema (CORE-039).
class MenuOption<T> extends PopupMenuItem<T> {
  MenuOption({
    super.key,
    required T super.value,
    required String label,
    required bool selected,
    String? hint,
    IconData? icon,
    IconData selectedIcon = Icons.check,
  }) : super(
         padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
         child: _MenuOptionRow(
           label: label,
           selected: selected,
           hint: hint,
           icon: icon,
           selectedIcon: selectedIcon,
         ),
       );
}

class _MenuOptionRow extends StatelessWidget {
  const _MenuOptionRow({
    required this.label,
    required this.selected,
    required this.hint,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final bool selected;
  final String? hint;
  final IconData? icon;
  final IconData selectedIcon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = this.icon;
    final hint = this.hint;
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.primary.withValues(alpha: 0.12) : null,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? colors.primary : colors.onSurface,
                    ),
                  ),
                  if (hint != null)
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
            const SizedBox(width: AppSpacing.md),
            // El hueco del ✓ se reserva siempre: los textos no bailan
            SizedBox(
              width: 18,
              child: selected
                  ? Icon(selectedIcon, size: 18, color: colors.primary)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
