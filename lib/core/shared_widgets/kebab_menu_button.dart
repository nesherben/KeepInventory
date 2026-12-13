import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/feedback_service.dart';

/// Opción de un [KebabMenuButton].
class KebabAction {
  const KebabAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Borrar: el icono va en rojo.
  final bool destructive;
}

/// Botón ⋮ cuyos puntos vuelan y se convierten en los iconos del menú
/// (CORE-028). El menú es el de Flutter (colocación, foco y TalkBack); los
/// puntos se pintan en una capa superior que no recibe toques.
class KebabMenuButton extends StatefulWidget {
  const KebabMenuButton({
    super.key,
    required this.actions,
    this.enabled = true,
    this.tooltip,
    this.iconSize = 24,
    this.padding = const EdgeInsets.all(8),
  });

  final List<KebabAction> actions;
  final bool enabled;
  final String? tooltip;
  final double iconSize;
  final EdgeInsetsGeometry padding;

  @override
  State<KebabMenuButton> createState() => _KebabMenuButtonState();
}

class _KebabMenuButtonState extends State<KebabMenuButton>
    with SingleTickerProviderStateMixin {
  static const double _itemIconSize = 20;

  late final AnimationController _flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 200),
  );
  final _buttonIconKey = GlobalKey();
  List<GlobalKey> _itemKeys = const [];

  /// Puntos en vuelo: los iconos del menú se ocultan mientras tanto. No se
  /// libera porque el menú puede seguir cerrándose cuando el botón ya no está.
  final _flying = ValueNotifier(false);
  OverlayEntry? _layer;
  bool _open = false;

  @override
  void dispose() {
    _removeLayer();
    _flight.dispose();
    // El menú no se puede redibujar mientras se desmonta el botón
    final flying = _flying;
    WidgetsBinding.instance.addPostFrameCallback((_) => flying.value = false);
    super.dispose();
  }

  void _removeLayer() {
    _layer?.remove();
    _layer?.dispose();
    _layer = null;
  }

  void _showLayer() {
    if (_layer != null) return;
    final colors = Theme.of(context).colorScheme;
    final overlay = Navigator.of(context).overlay!;
    _layer = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _DotsPainter(
                flight: _flight,
                overlay: overlay,
                button: _buttonIconKey,
                items: _itemKeys,
                icons: [for (final a in widget.actions) a.icon],
                iconColors: [
                  for (final a in widget.actions) _colorOf(a, colors),
                ],
                dotColor: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_layer!);
  }

  static Color _colorOf(KebabAction action, ColorScheme colors) =>
      action.destructive ? colors.error : colors.onSurfaceVariant;

  void _onOpened() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _flying.value = true;
    setState(() => _open = true);
    // El menú se añade justo después de este aviso: la capa va encima de él
    scheduleMicrotask(() {
      if (!mounted || !_open) return;
      _showLayer();
      _flight.forward(from: 0).whenComplete(() {
        if (mounted && _open) _land();
      });
    });
  }

  /// Los puntos ya son iconos: siguen los del propio menú.
  void _land() {
    _flying.value = false;
    _removeLayer();
  }

  void _onCanceled() {
    if (!_open) return;
    _open = false;
    _flying.value = true;
    _showLayer();
    _flight.reverse().whenComplete(() {
      if (!mounted || _open) return;
      _land();
      setState(() {});
    });
  }

  void _onSelected(int index) {
    if (_open) {
      _flight.stop();
      _land();
      setState(() => _open = false);
    }
    FeedbackService.select();
    widget.actions[index].onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return PopupMenuButton<int>(
      enabled: widget.enabled,
      tooltip: widget.tooltip,
      padding: widget.padding,
      iconSize: widget.iconSize,
      iconColor: colors.onSurfaceVariant,
      popUpAnimationStyle: reduce
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: Duration(milliseconds: 300),
              reverseDuration: Duration(milliseconds: 200),
            ),
      icon: Opacity(
        // Los puntos se han ido al menú
        opacity: _open || _layer != null ? 0 : 1,
        child: Icon(Icons.more_vert, key: _buttonIconKey),
      ),
      onOpened: _onOpened,
      onCanceled: _onCanceled,
      onSelected: _onSelected,
      itemBuilder: _buildItems,
    );
  }

  /// Flutter construye las opciones antes de avisar con `onOpened`: las claves
  /// de los iconos se crean aquí, nuevas en cada apertura.
  List<PopupMenuEntry<int>> _buildItems(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    _itemKeys = [for (final _ in widget.actions) GlobalKey()];
    return [
      for (final (i, action) in widget.actions.indexed)
        PopupMenuItem(
          value: i,
          child: Row(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: _flying,
                builder: (_, flying, icon) =>
                    Opacity(opacity: flying ? 0 : 1, child: icon),
                child: Icon(
                  action.icon,
                  key: _itemKeys[i],
                  size: _itemIconSize,
                  color: _colorOf(action, colors),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(action.label)),
            ],
          ),
        ),
    ];
  }
}

/// Pinta los tres puntos viajando hasta los iconos. Las posiciones se miden
/// en cada fotograma: el menú aún se está abriendo y puede recolocarse.
class _DotsPainter extends CustomPainter {
  _DotsPainter({
    required this.flight,
    required this.overlay,
    required this.button,
    required this.items,
    required this.icons,
    required this.iconColors,
    required this.dotColor,
  }) : super(repaint: flight);

  final Animation<double> flight;
  final OverlayState overlay;
  final GlobalKey button;
  final List<GlobalKey> items;
  final List<IconData> icons;
  final List<Color> iconColors;
  final Color dotColor;

  Rect? _rectOf(GlobalKey key) {
    // Sin `findRenderObject`: el botón o el menú pueden haberse quitado en
    // este mismo fotograma y solo interesa si siguen pintándose
    final box = (key.currentContext as Element?)?.renderObject;
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final overlay = this.overlay.context.findRenderObject();
    return box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final from = _rectOf(button);
    if (from == null || items.isEmpty) return;
    // Con menos opciones que puntos, los sobrantes van al último icono
    final count = math.max(3, items.length);
    for (var i = 0; i < count; i++) {
      final target = math.min(i, items.length - 1);
      final to = _rectOf(items[target]);
      if (to == null) continue;
      final start = math.min(i, 2) * 0.1;
      final t = ((flight.value - start) / 0.8).clamp(0.0, 1.0);
      // Centros y radio de los puntos de Icons.more_vert (rejilla de 24)
      final unit = from.width / 24;
      final dot = from.center.translate(0, (math.min(i, 2) - 1) * 6 * unit);
      final center = Offset.lerp(
        dot,
        to.center,
        Curves.easeInOutCubic.transform(t),
      )!;
      final morph = const Interval(0.55, 1).transform(t);
      final color = Color.lerp(dotColor, iconColors[target], t)!;
      if (morph < 1) {
        canvas.drawCircle(
          center,
          2 * unit * (1 + morph),
          Paint()..color = color.withValues(alpha: 1 - morph),
        );
      }
      if (i < items.length && morph > 0) {
        _paintIcon(canvas, icons[i], center, to.width * morph, color, morph);
      }
    }
  }

  void _paintIcon(
    Canvas canvas,
    IconData icon,
    Offset center,
    double size,
    Color color,
    double alpha,
  ) {
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          inherit: false,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          height: 1,
          color: color.withValues(alpha: alpha),
        ),
      ),
    )..layout();
    text.paint(canvas, center - text.size.center(Offset.zero));
    text.dispose();
  }

  @override
  bool shouldRepaint(_DotsPainter old) => true;
}
