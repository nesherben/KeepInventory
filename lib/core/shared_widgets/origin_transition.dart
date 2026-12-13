import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Abre [pageBuilder] (a pantalla completa, con su panel o diálogo dentro)
/// creciendo desde el botón [origin] y, al cerrar, lo encoge hasta él
/// (CORE-027). El panel se maqueta con su tamaño final desde el principio:
/// solo se recorta, así que ni el teclado ni los campos dan saltos.
class OriginDialogRoute<T> extends RawDialogRoute<T> {
  OriginDialogRoute({
    required BuildContext context,
    required GlobalKey origin,
    required WidgetBuilder pageBuilder,
    super.barrierDismissible,
    super.barrierColor = Colors.black54,
  }) : _reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false,
       super(
         barrierLabel: MaterialLocalizations.of(context)
             .modalBarrierDismissLabel,
         pageBuilder: (context, _, _) => Builder(builder: pageBuilder),
         transitionBuilder: (context, animation, _, child) =>
             OriginReveal(animation: animation, origin: origin, child: child),
       );

  final bool _reduce;

  @override
  Duration get transitionDuration =>
      _reduce ? Duration.zero : const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration =>
      _reduce ? Duration.zero : const Duration(milliseconds: 220);
}

/// Pantalla modal que crece desde la tarjeta [origin] y, al volver, se
/// encoge hasta ella (DASH-017).
class OriginPageRoute<T> extends PageRouteBuilder<T> {
  OriginPageRoute({
    required BuildContext context,
    required GlobalKey origin,
    required WidgetBuilder builder,
  }) : _reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false,
       super(
         // Es modal: detrás se sigue viendo la pantalla de la tarjeta
         opaque: false,
         barrierColor: Colors.black54,
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: (context, animation, _, child) => FadeTransition(
           // Pegada a la tarjeta se funde con ella: no aparece ni desaparece
           // de golpe
           opacity: _blend.animate(animation),
           child: OriginReveal(
             animation: animation,
             origin: origin,
             fromCard: true,
             child: child,
           ),
         ),
       );

  static final _blend = CurveTween(curve: const Interval(0, 0.25));

  final bool _reduce;

  @override
  Duration get transitionDuration =>
      _reduce ? Duration.zero : const Duration(milliseconds: 350);

  @override
  Duration get reverseTransitionDuration =>
      _reduce ? Duration.zero : const Duration(milliseconds: 280);
}

/// Recorta [child] entre el rectángulo de [origin] y el de su panel (el primer
/// [Material] que contiene) según [animation].
class OriginReveal extends StatefulWidget {
  const OriginReveal({
    super.key,
    required this.animation,
    required this.origin,
    required this.child,
    this.fromCard = false,
  });

  final Animation<double> animation;
  final GlobalKey origin;

  /// El origen es una tarjeta: se usa su color y no se dibuja el «+».
  final bool fromCard;
  final Widget child;

  @override
  State<OriginReveal> createState() => _OriginRevealState();
}

class _OriginRevealState extends State<OriginReveal> {
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  Element? _panel;

  @override
  void dispose() {
    _curve.dispose();
    super.dispose();
  }

  RenderBox? _panelBox() {
    if (!mounted) return null;
    if (_panel == null || !_panel!.mounted) {
      _panel = null;
      void visit(Element element) {
        if (_panel != null) return;
        final widget = element.widget;
        if (widget is Material && widget.type != MaterialType.transparency) {
          _panel = element;
        } else {
          element.visitChildElements(visit);
        }
      }

      (context as Element).visitChildElements(visit);
    }
    return _usable(_panel?.renderObject);
  }

  /// Null si el botón ya no está en pantalla.
  RenderBox? _originBox() =>
      _usable((widget.origin.currentContext as Element?)?.renderObject);

  static RenderBox? _usable(RenderObject? box) =>
      box is RenderBox && box.attached && box.hasSize ? box : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fab = theme.floatingActionButtonTheme;
    return _RevealBox(
      animation: _curve,
      panelBox: _panelBox,
      originBox: _originBox,
      // En oscuro el color del botón es translúcido: se asienta sobre el fondo
      color: widget.fromCard
          ? theme.cardColor
          : Color.alphaBlend(
              fab.backgroundColor ?? theme.colorScheme.primaryContainer,
              theme.colorScheme.surface,
            ),
      iconColor: widget.fromCard
          ? null
          : fab.foregroundColor ?? theme.colorScheme.onPrimaryContainer,
      child: RepaintBoundary(child: widget.child),
    );
  }
}

class _RevealBox extends SingleChildRenderObjectWidget {
  const _RevealBox({
    required this.animation,
    required this.panelBox,
    required this.originBox,
    required this.color,
    required this.iconColor,
    required super.child,
  });

  final Animation<double> animation;
  final ValueGetter<RenderBox?> panelBox;
  final ValueGetter<RenderBox?> originBox;
  final Color color;
  final Color? iconColor;

  @override
  RenderOriginReveal createRenderObject(BuildContext context) =>
      RenderOriginReveal(animation, panelBox, originBox, color, iconColor);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderOriginReveal renderObject,
  ) {
    renderObject
      ..color = color
      ..iconColor = iconColor
      ..markNeedsPaint();
  }
}

/// Solo cambia el pintado: los toques llegan al formulario desde el primer
/// momento, aunque la zona tocada aún no se vea.
class RenderOriginReveal extends RenderProxyBox {
  RenderOriginReveal(
    this._animation,
    this._panelBox,
    this._originBox,
    this.color,
    this.iconColor,
  );

  /// Radio del botón flotante (tema de la app).
  static const double _buttonRadius = 16;

  /// Radio superior de los paneles (tema de la app).
  static const double _panelRadius = 20;

  final Animation<double> _animation;
  final ValueGetter<RenderBox?> _panelBox;
  final ValueGetter<RenderBox?> _originBox;
  Color color;

  /// Color del «+»; null = sin él.
  Color? iconColor;

  final _clipLayer = LayerHandle<ClipRRectLayer>();
  final _opacityLayer = LayerHandle<OpacityLayer>();

  /// Lo que se ve ahora mismo; null = todo (terminada) o fundido sin botón.
  @visibleForTesting
  RRect? get visibleRect {
    final t = _animation.value;
    if (t >= 1) return null;
    final panel = _panelBox();
    final origin = _originBox();
    if (panel == null || origin == null) return null;
    Rect local(RenderBox box) => Rect.fromPoints(
      globalToLocal(box.localToGlobal(Offset.zero)),
      globalToLocal(box.localToGlobal(box.size.bottomRight(Offset.zero))),
    );
    // Arriba redondeado hasta el final; abajo las esquinas las pone el panel
    final top = Radius.circular(lerpDouble(_buttonRadius, _panelRadius, t)!);
    final bottom = Radius.circular(lerpDouble(_buttonRadius, 0, t)!);
    return RRect.fromRectAndCorners(
      Rect.lerp(local(origin), local(panel), t)!,
      topLeft: top,
      topRight: top,
      bottomLeft: bottom,
      bottomRight: bottom,
    );
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _animation.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _animation.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    _opacityLayer.layer = null;
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final t = _animation.value;
    if (t >= 1) {
      _clipLayer.layer = null;
      _opacityLayer.layer = null;
      super.paint(context, offset);
      return;
    }
    final rect = visibleRect;
    if (rect == null) {
      _clipLayer.layer = null;
      _opacityLayer.layer = context.pushOpacity(
        offset,
        (t * 255).round().clamp(0, 255),
        super.paint,
        oldLayer: _opacityLayer.layer,
      );
      return;
    }
    _opacityLayer.layer = null;
    _clipLayer.layer = context.pushClipRRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      rect,
      (context, offset) {
        super.paint(context, offset);
        // Capa con el color del botón y el «+», que deja ver el formulario
        final alpha = 1 - ((t - 0.15) / 0.4).clamp(0.0, 1.0);
        if (alpha == 0) return;
        final area = rect.shift(offset);
        context.canvas.drawRRect(
          area,
          Paint()..color = color.withValues(alpha: alpha),
        );
        final icon = iconColor;
        if (icon == null) return;
        final plus = Paint()
          ..color = icon.withValues(alpha: alpha)
          ..strokeWidth = 2;
        final c = area.center;
        context.canvas
          ..drawLine(c.translate(-7, 0), c.translate(7, 0), plus)
          ..drawLine(c.translate(0, -7), c.translate(0, 7), plus);
      },
      oldLayer: _clipLayer.layer,
    );
  }
}
