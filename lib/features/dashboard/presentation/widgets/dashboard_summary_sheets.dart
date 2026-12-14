import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/adaptive_form.dart';
import '../../../../core/shared_widgets/app_ui.dart';

import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';

/// Ficha (bottom sheet) con la explicación de una cifra del Inicio y,
/// opcionalmente, su detalle y un botón de acceso a la pantalla completa.
void showSummarySheet(
  BuildContext context, {
  required IconData icon,
  required Color color,
  required String title,
  required String value,
  required String info,
  Widget? valueNote,
  bool countFirst = false,
  List<Widget> details = const [],
  String? actionLabel,
  VoidCallback? onAction,
}) {
  showAppSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheetContext) => SingleChildScrollView(
      // Por encima de la barra de navegación por botones
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + bottomSafeInset(sheetContext),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabecera igual en todas las fichas. Importes: título a la
          // izquierda y cifra grande a la derecha (misma X en todas).
          // Recuentos: el número grande delante, como una frase («5 Tickets
          // de hoy»)
          Row(
            children: [
              IconBadge(icon, color: color, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: countFirst
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            value,
                            maxLines: 1,
                            softWrap: false,
                            style: _headerValueStyle(
                              sheetContext,
                              value,
                              MediaQuery.sizeOf(sheetContext).width * 0.4,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          // Si un importe largo no cabe, se reduce la cifra,
                          // no el título
                          Text(
                            value,
                            maxLines: 1,
                            softWrap: false,
                            style: _headerValueStyle(
                              sheetContext,
                              value,
                              MediaQuery.sizeOf(sheetContext).width * 0.55,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Línea bajo la cifra (comparación, ticket medio…): su hueco se
          // reserva siempre para que la explicación caiga a la misma altura
          // en todas las fichas
          SizedBox(
            height: MediaQuery.textScalerOf(sheetContext).scale(14 * 1.3),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: valueNote ?? const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            info,
            style: TextStyle(
              fontSize: 14,
              height: 1.35,
              color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
            ),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ...details,
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton.tonal(
              onPressed: () {
                Navigator.pop(sheetContext);
                onAction();
              },
              child: Text(actionLabel),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Fila de detalle de una ficha: texto a la izquierda, valor a la derecha.
Widget summaryDetailRow(
  String left,
  String right, {
  Color? rightColor,
  Widget? leading,
  String? leftNote,
  String? struck,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 10),
  child: Row(
    children: [
      if (leading != null) ...[leading, const SizedBox(width: 10)],
      Expanded(
        child: Builder(
          builder: (context) => Text.rich(
            TextSpan(
              text: left,
              children: [
                // Nota pequeña en gris tras el texto (p. ej. lo devuelto)
                if (leftNote != null)
                  TextSpan(
                    text: '  ·  $leftNote',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      // Importe anterior tachado (p. ej. el precio original de un ticket
      // con devolución) antes del importe actual
      if (struck != null)
        Builder(
          builder: (context) => Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: AmountText(
              struck,
              alignment: AlignmentDirectional.centerEnd,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        ),
      AmountText(
        right,
        alignment: AlignmentDirectional.centerEnd,
        style: TextStyle(fontWeight: FontWeight.w700, color: rightColor),
      ),
    ],
  ),
);

/// Lista de filas de detalle de una ficha, en un recuadro plano con borde
/// de 1 px y separadores (mismo estilo que las tarjetas de la app).
Widget summaryDetailList(BuildContext context, List<Widget> rows) {
  final colors = Theme.of(context).colorScheme;
  return Container(
    decoration: BoxDecoration(
      border: Border.all(color: colors.outlineVariant),
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(height: 1, color: colors.outlineVariant),
          rows[i],
        ],
      ],
    ),
  );
}

/// Cifra de la cabecera: 40 px, o menos si el importe no cabe en [maxWidth].
TextStyle _headerValueStyle(
  BuildContext context,
  String value,
  double maxWidth,
) {
  TextStyle style(double size) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    height: 1,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  final painter = TextPainter(
    text: TextSpan(text: value, style: style(40)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return style(width > maxWidth ? 40 * maxWidth / width : 40);
}
