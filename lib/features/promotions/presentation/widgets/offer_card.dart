import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/kebab_menu_button.dart';

/// Tarjeta de promoción o combo, con el mismo patrón que el inventario:
/// tocar la tarjeta = editar; ⋮ = resto de acciones.
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.icon,
    required this.title,
    required this.lines,
    required this.onTap,
    required this.actions,
    this.iconColor,
    this.highlight,
    this.mark,
  });

  final IconData icon;

  /// Letra junto al icono, para distinguirla (combos).
  final String? mark;
  final Color? iconColor;
  final String title;

  /// Líneas de detalle bajo el título (regla, productos, ahorro…).
  final List<String> lines;

  /// Línea opcional destacada (p. ej. el ahorro).
  final String? highlight;
  final VoidCallback onTap;
  final List<KebabAction> actions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(icon, color: iconColor, text: mark),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      line,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (highlight != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      highlight!,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          KebabMenuButton(actions: actions),
        ],
      ),
    );
  }
}
