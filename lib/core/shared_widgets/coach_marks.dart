import 'dart:async';

import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../services/app_preferences.dart';
import '../services/feedback_service.dart';
import 'app_ui.dart';

/// Un paso de una guía: qué elemento se ilumina y qué se dice de él.
class CoachStep {
  const CoachStep({required this.target, required this.text, this.title});

  /// Clave del widget que se resalta (debe estar en pantalla).
  final GlobalKey target;
  final String? title;
  final String text;
}

/// Guía "mini tutorial" sobre la propia pantalla: oscurece el fondo, ilumina un
/// elemento y lo explica en una burbuja corta. El hueco iluminado deja pasar
/// los toques, así que se puede probar el elemento en el momento.
abstract final class CoachMarks {
  static final List<VoidCallback> _closers = [];

  /// Cierra las guías abiertas (al navegar a otra pantalla o abrir un
  /// formulario no deben quedarse encima).
  static void dismissAll() {
    for (final close in List.of(_closers)) {
      close();
    }
  }

  /// true mientras hay una guía en pantalla.
  static bool get isShowing => _closers.isNotEmpty;

  /// Muestra los [steps] uno a uno. Los que no estén en pantalla se saltan.
  /// Devuelve cuando se termina o se salta.
  static Future<void> show(
    BuildContext context, {
    required List<CoachStep> steps,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null || steps.isEmpty) return Future.value();
    final completer = Completer<void>();
    late final OverlayEntry entry;
    void closeEntry() {
      if (completer.isCompleted) return;
      _closers.remove(closeEntry);
      entry.remove();
      completer.complete();
    }

    entry = OverlayEntry(
      builder: (_) => CoachOverlay(steps: steps, onClose: () => closeEntry()),
    );
    overlay.insert(entry);
    _closers.add(closeEntry);
    return completer.future;
  }
}

/// Capa con el recorte y la burbuja. Pública para poder probarla.
class CoachOverlay extends StatefulWidget {
  const CoachOverlay({super.key, required this.steps, required this.onClose});

  final List<CoachStep> steps;
  final VoidCallback onClose;

  @override
  State<CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends State<CoachOverlay>
    with TickerProviderStateMixin {
  /// Pasos con su elemento en pantalla, en el momento de empezar.
  late List<CoachStep> _steps;
  int _index = 0;
  Rect? _rect;

  // Animaciones: entrada/salida del fondo, el hueco que se desliza de un
  // elemento al siguiente, la burbuja que aparece y la onda que señala
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final AnimationController _bubble = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 140),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  Rect? _fromRect;
  bool _closing = false;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void initState() {
    super.initState();
    _steps = widget.steps;
    WidgetsBinding.instance.addPostFrameCallback((_) => _goTo(0));
  }

  @override
  void dispose() {
    _fade.dispose();
    _move.dispose();
    _bubble.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Rect? _measure(GlobalKey key) {
    final context = key.currentContext;
    final box = context?.findRenderObject();
    if (context == null || box is! RenderBox || !box.attached) return null;
    if (!box.hasSize) return null;
    // Relativo a esta capa: con la barra lateral de tablet la capa no empieza
    // en x = 0 de la pantalla
    final layer = this.context.findRenderObject();
    final origin = layer is RenderBox && layer.attached
        ? layer.globalToLocal(box.localToGlobal(Offset.zero))
        : box.localToGlobal(Offset.zero);
    return origin & box.size;
  }

  /// Hueco mostrado ahora mismo (a mitad del deslizamiento si lo hay).
  Rect? get _currentRect {
    final to = _rect, from = _fromRect;
    if (to == null) return null;
    if (from == null) return to;
    return Rect.lerp(from, to, Curves.easeInOutCubic.transform(_move.value));
  }

  /// Va al paso [index]: lo trae a la vista, lo mide y salta los que no existan.
  Future<void> _goTo(int index) async {
    final first = _rect == null;
    // La burbuja anterior se va antes de moverse
    if (!first && !_reduceMotion) await _bubble.reverse();
    if (!mounted) return;
    var i = index;
    while (i < _steps.length) {
      final context = _steps[i].target.currentContext;
      if (context != null && context.mounted) {
        try {
          await Scrollable.ensureVisible(
            context,
            alignment: 0.5,
            duration: const Duration(milliseconds: 250),
          );
        } catch (_) {
          // Sin Scrollable: ya está a la vista
        }
        if (!mounted) return;
        final rect = _measure(_steps[i].target);
        if (rect != null) {
          await _show(i, rect, first: first);
          return;
        }
      }
      i++;
    }
    _close();
  }

  Future<void> _show(int i, Rect rect, {required bool first}) async {
    setState(() {
      _fromRect = first ? null : _currentRect;
      _index = i;
      _rect = rect;
    });
    if (_reduceMotion) {
      _fade.value = 1;
      _move.value = 1;
      _bubble.value = 1;
      return;
    }
    if (first) {
      await _fade.forward();
    } else {
      await _move.forward(from: 0);
    }
    if (!mounted) return;
    _bubble.forward(from: 0);
    _pulse.repeat(count: 3);
  }

  void _next() {
    if (_bubble.isAnimating && _bubble.status == AnimationStatus.reverse) {
      return;
    }
    FeedbackService.tap();
    if (_index + 1 >= _steps.length) {
      _close();
    } else {
      _goTo(_index + 1);
    }
  }

  /// Se desvanece y luego se quita.
  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _pulse.stop();
    if (!_reduceMotion && mounted) {
      _bubble.reverse();
      await _fade.reverse();
    }
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final rect = _rect;
    if (rect == null) return const SizedBox.shrink();
    // Tamaño de esta capa (con la barra lateral de tablet es menor que la
    // pantalla), no el de la pantalla: así la burbuja nunca se sale
    final layer = this.context.findRenderObject();
    final screen = layer is RenderBox && layer.hasSize
        ? layer.size
        : MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    // Con un poco de margen, pero sin salirse de la capa: un elemento a todo
    // el ancho (pestañas, filtros) dejaría el borde y las esquinas fuera
    final bounds = (Offset.zero & screen).deflate(3);
    Rect holeOf(Rect r) => r.inflate(6).intersect(bounds);
    final hole = holeOf(rect);
    final step = _steps[_index];
    final last = _index == _steps.length - 1;

    // La burbuja va en el lado con más sitio; si ninguno basta (elemento muy
    // grande) se ancla al borde inferior, encima del elemento
    const bubbleHeight = 190.0;
    final spaceBelow = screen.height - hole.bottom - 12 - padding.bottom;
    final spaceAbove = hole.top - 12 - padding.top;
    final below = spaceBelow >= bubbleHeight
        ? (spaceAbove < bubbleHeight || hole.center.dy < screen.height * 0.55)
        : false;
    final above = !below && spaceAbove >= bubbleHeight;
    final width = (screen.width - 32).clamp(0.0, 360.0);
    final left = (hole.center.dx - width / 2).clamp(
      16.0,
      (screen.width - width - 16).clamp(16.0, double.infinity),
    );

    Widget absorber(Rect r) => Positioned.fromRect(
      rect: r,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: const SizedBox.expand(),
      ),
    );

    // La burbuja entra desde el lado del elemento, creciendo un poco
    final bubbleIn = CurvedAnimation(
      parent: _bubble,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    );

    return Stack(
      children: [
        // Fondo oscuro con un hueco en el elemento (solo se pinta)
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _SpotlightPainter(
                repaint: Listenable.merge([_fade, _move, _pulse]),
                hole: () => holeOf(_currentRect ?? rect),
                fade: () => _fade.value,
                pulse: () => _pulse.isAnimating ? _pulse.value : null,
              ),
            ),
          ),
        ),
        // En el hueco los toques pasan, pero los arrastres se quedan aquí:
        // solo la guía mueve la pantalla (CORE-026)
        Positioned.fromRect(
          rect: hole,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragUpdate: (_) {},
            onHorizontalDragUpdate: (_) {},
            child: const SizedBox.expand(),
          ),
        ),
        // Cuatro bandas que absorben los toques alrededor del hueco; el hueco
        // queda libre para tocar el elemento de verdad
        absorber(Rect.fromLTRB(0, 0, screen.width, hole.top)),
        absorber(Rect.fromLTRB(0, hole.bottom, screen.width, screen.height)),
        absorber(Rect.fromLTRB(0, hole.top, hole.left, hole.bottom)),
        absorber(
          Rect.fromLTRB(hole.right, hole.top, screen.width, hole.bottom),
        ),
        Positioned(
          left: left,
          width: width,
          top: below ? hole.bottom + 12 : null,
          bottom: below
              ? null
              : above
              ? screen.height - hole.top + 12
              : padding.bottom + 16,
          child: SafeArea(
            top: false,
            bottom: false,
            child: FadeTransition(
              opacity: _bubble,
              child: AnimatedBuilder(
                animation: bubbleIn,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, (1 - bubbleIn.value) * (below ? -14 : 14)),
                  child: Transform.scale(
                    scale: 0.92 + 0.08 * bubbleIn.value,
                    alignment: below
                        ? Alignment.topCenter
                        : Alignment.bottomCenter,
                    child: child,
                  ),
                ),
                child: _Bubble(
                  step: step,
                  index: _index,
                  total: _steps.length,
                  last: last,
                  onNext: _next,
                  onSkip: _close,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({
    required Listenable repaint,
    required this.hole,
    required this.fade,
    required this.pulse,
  }) : super(repaint: repaint);

  final Rect Function() hole;
  final double Function() fade;

  /// Avance de la onda (0–1) o null si no hay.
  final double? Function() pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = fade();
    if (opacity <= 0) return;
    final rrect = RRect.fromRectAndRadius(
      hole(),
      const Radius.circular(AppRadius.lg),
    );
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(rrect);
    canvas.drawPath(
      path,
      Paint()..color = Colors.black.withValues(alpha: 0.72 * opacity),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.9 * opacity),
    );
    // Onda suave que sale del borde para señalar el elemento
    final p = pulse();
    if (p != null) {
      final t = Curves.easeOut.transform(p);
      canvas.drawRRect(
        rrect.inflate(12 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: 0.5 * (1 - t) * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => true;
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.step,
    required this.index,
    required this.total,
    required this.last,
    required this.onNext,
    required this.onSkip,
  });

  final CoachStep step;
  final int index;
  final int total;
  final bool last;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (step.title != null) ...[
              Text(
                step.title!,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(step.text, style: const TextStyle(fontSize: 14, height: 1.35)),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: total > 1
                      ? Text(
                          context.l10n.coachStepCount(index + 1, total),
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                // Wrap: en un ancho estrecho los botones pasan a otra línea
                Flexible(
                  flex: 3,
                  fit: FlexFit.tight,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      if (!last)
                        TextButton(
                          onPressed: () {
                            FeedbackService.tap();
                            onSkip();
                          },
                          child: Text(context.l10n.coachSkip),
                        ),
                      FilledButton(
                        onPressed: onNext,
                        child: Text(
                          last
                              ? context.l10n.coachDone
                              : context.l10n.coachNext,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Guías por pantalla: salen solas la primera vez y se pueden repetir.
abstract final class CoachGuide {
  /// Muestra la guía [id] solo si no se ha visto, tras una breve espera para
  /// que la pantalla termine de montarse. No sale si aún no se ha visto el
  /// tutorial de bienvenida ni si hay otra pantalla encima.
  static Future<void> showOnce(
    BuildContext context,
    String id,
    List<CoachStep> Function() steps,
  ) async {
    if (AppPreferences.isCoachSeen(id) || !AppPreferences.tutorialSeen) return;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!context.mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    await replay(context, id, steps);
  }

  /// Guía que depende del contenido: vacía invita a crear el primero y con
  /// elementos [steps] enseña además el primero. Quien la vio con la pantalla
  /// vacía verá solo [itemStep] la primera vez que haya algún elemento.
  static Future<void> showForContent(
    BuildContext context,
    String id, {
    required bool hasItems,
    required List<CoachStep> Function() steps,
    required CoachStep Function() itemStep,
  }) async {
    if (!AppPreferences.tutorialSeen) return;
    final itemId = '$id.item';
    final full = !AppPreferences.isCoachSeen(id);
    if (!full && (!hasItems || AppPreferences.isCoachSeen(itemId))) return;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!context.mounted || CoachMarks.isShowing) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    // Solo el paso del elemento: si no está a la vista (búsqueda, filtro) se
    // deja para otra vez en vez de darlo por visto sin enseñarlo
    if (!full && itemStep().target.currentContext == null) return;
    if (hasItems) await AppPreferences.markCoachSeen(itemId);
    if (!context.mounted) return;
    await replay(context, id, full ? steps : () => [itemStep()]);
  }

  /// Muestra la guía [id] (aunque ya se haya visto) y la da por vista.
  static Future<void> replay(
    BuildContext context,
    String id,
    List<CoachStep> Function() steps,
  ) async {
    await AppPreferences.markCoachSeen(id);
    if (!context.mounted) return;
    await CoachMarks.show(context, steps: steps());
  }
}

/// Botón «?» de la barra que repite la guía de la pantalla: al tocarlo, el
/// icono da un pequeño meneo (como quien levanta la mano) y abre la guía.
class HelpButton extends StatefulWidget {
  const HelpButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<HelpButton> createState() => _HelpButtonState();
}

class _HelpButtonState extends State<HelpButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  // Giro (radianes) y tamaño a lo largo del meneo
  static final _turn = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.32), weight: 18),
    TweenSequenceItem(tween: Tween(begin: -0.32, end: 0.24), weight: 24),
    TweenSequenceItem(tween: Tween(begin: 0.24, end: -0.12), weight: 22),
    TweenSequenceItem(
      tween: Tween(
        begin: -0.12,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 36,
    ),
  ]);
  static final _grow = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.18,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.18,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 70,
    ),
  ]);

  @override
  void dispose() {
    _wiggle.dispose();
    super.dispose();
  }

  void _press() {
    FeedbackService.guide();
    if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _wiggle.forward(from: 0);
    }
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.coachHelpTooltip,
      onPressed: _press,
      icon: AnimatedBuilder(
        animation: _wiggle,
        builder: (context, child) => Transform.rotate(
          angle: _turn.transform(_wiggle.value),
          child: Transform.scale(
            scale: _grow.transform(_wiggle.value),
            child: child,
          ),
        ),
        child: const Icon(Icons.help_outline),
      ),
    );
  }
}
