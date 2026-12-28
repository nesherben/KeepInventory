import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

/// Icono de los servicios en toda la app (INV-016).
const IconData serviceIcon = Icons.handyman_outlined;

/// Indicativo «Servicio»: ocupa el sitio del stock, que un servicio no tiene,
/// y marca sus líneas en el carrito y en los tickets (SALES-030).
class ServiceTag extends StatelessWidget {
  const ServiceTag({super.key, this.fontSize = 12});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(serviceIcon, size: fontSize + 2, color: colors.primary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            context.l10n.itemTypeService,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
