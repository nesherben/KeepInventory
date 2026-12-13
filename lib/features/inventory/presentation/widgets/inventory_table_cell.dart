import 'package:flutter/material.dart';

/// Celda de texto editable de la tabla de inventario: sin recuadro (más
/// limpia de leer); al tocarla muestra el efecto y abre la edición.
class InventoryTableCell extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool bold;
  final Color? textColor;

  /// Líneas antes de cortar con puntos suspensivos (según el ancho real).
  final int maxLines;
  final double verticalPadding;

  const InventoryTableCell({
    super.key,
    required this.text,
    required this.onTap,
    this.bold = false,
    this.textColor,
    this.maxLines = 1,
    this.verticalPadding = 8,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      // Sin margen a los lados: el texto queda alineado con su cabecera
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        child: Text(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
            color: textColor ?? Theme.of(context).colorScheme.onSurface,
            // Cifras del mismo ancho: los importes quedan en columna
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
