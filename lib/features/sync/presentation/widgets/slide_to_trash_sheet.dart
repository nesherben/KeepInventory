import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/services/feedback_service.dart';
import '../../../../core/shared_widgets/app_ui.dart';

/// Último paso del borrado total: arrastrar la base de datos a la papelera.
///
/// Devuelve `true` solo si el usuario la suelta dentro de la papelera;
/// `false`/`null` si cancela o cierra la hoja.
Future<bool> showSlideToTrashSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isDismissible: true,
    showDragHandle: true,
    builder: (_) => const SlideToTrashSheet(),
  );
  return result == true;
}

class SlideToTrashSheet extends StatelessWidget {
  const SlideToTrashSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.trashSlideTitle,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.l10n.trashSlideHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xl),
            SlideToTrash(onCompleted: () => Navigator.pop(context, true)),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.l10n.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pista con la base de datos a la izquierda y una papelera a la derecha.
///
/// - Se arrastra desde cualquier punto de la pista; la papelera crece y se
///   abre al acercarse (vibración breve al entrar en la zona de soltar).
/// - Soltar antes del 85 % (sin un gesto rápido hacia la papelera) la
///   devuelve a su sitio con un rebote.
/// - Soltar al final o lanzarla rápido la "tira": vuela en arco dentro de la
///   papelera, esta se aplasta y se sacude (golpe con vibración y sonido) y
///   entonces llama a [onCompleted].
class SlideToTrash extends StatefulWidget {
  const SlideToTrash({super.key, required this.onCompleted});

  final VoidCallback onCompleted;

  static const thumbKey = ValueKey('slide-to-trash-thumb');

  @override
  State<SlideToTrash> createState() => _SlideToTrashState();
}

class _SlideToTrashState extends State<SlideToTrash>
    with TickerProviderStateMixin {
  static const double _height = 68;
  static const double _thumb = 56;
  static const double _padding = 6;
  static const double _threshold = 0.85;

  /// Velocidad (px/s) a partir de la cual un gesto hacia la papelera cuenta
  /// como lanzarla, aunque no haya llegado al final.
  static const double _flingVelocity = 1200;

  double _dx = 0;
  double _maxDx = 1;
  bool _completing = false;

  /// Desde dónde vuela al tirarla (para el arco).
  double _throwFrom = 0;

  late final AnimationController _returnController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  Animation<double>? _returnAnimation;

  /// 0 → 1: vuela a la papelera, cae dentro y la papelera se sacude.
  late final AnimationController _throwController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  double get _progress => (_dx / _maxDx).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _returnController.addListener(() {
      setState(() => _dx = _returnAnimation?.value ?? 0);
    });
    _throwController.addListener(() => setState(() {}));
    _throwController.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onCompleted();
    });
  }

  @override
  void dispose() {
    _returnController.dispose();
    _throwController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_completing) return;
    _returnController.stop();
    final wasNear = _progress >= _threshold;
    setState(() => _dx = (_dx + details.delta.dx).clamp(0.0, _maxDx));
    // Pequeño "clic" al entrar en la zona de soltar
    if (!wasNear && _progress >= _threshold) FeedbackService.select();
  }

  void _onDragEnd(DragEndDetails details) {
    if (_completing) return;
    final flung =
        details.primaryVelocity != null &&
        details.primaryVelocity! > _flingVelocity &&
        _progress > 0.25;
    if (_progress >= _threshold || flung) {
      _throwAway();
    } else {
      _returnAnimation = Tween(begin: _dx, end: 0.0).animate(
        CurvedAnimation(parent: _returnController, curve: Curves.easeOutBack),
      );
      _returnController.forward(from: 0);
    }
  }

  void _throwAway() {
    _completing = true;
    _throwFrom = _dx;
    // El golpe suena cuando cae dentro (a mitad del vuelo)
    Future.delayed(const Duration(milliseconds: 330), () {
      if (mounted) FeedbackService.limit();
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _throwController.value = 1;
      widget.onCompleted();
      return;
    }
    _throwController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final danger = colors.error;
    final near = _progress >= _threshold;
    final t = _throwController.value;

    // Vuelo (primer 45 %): de donde se soltó hasta la papelera, en arco,
    // encogiendo; luego desaparece dentro
    final fly = Curves.easeInCubic.transform((t / 0.45).clamp(0.0, 1.0));
    final flyX = _completing ? _throwFrom + (_maxDx - _throwFrom) * fly : _dx;
    final flyY = _completing ? -26 * math.sin(fly * math.pi) + 8 * fly : 0.0;
    final flyScale = _completing ? 1 - 0.75 * fly : 1.0;
    final flyOpacity = _completing
        ? (1 - ((t - 0.35) / 0.1)).clamp(0.0, 1.0)
        : 1.0;

    // Papelera: crece al acercarse; al recibirla se aplasta y rebota
    // (45–70 %) y luego se sacude (60–100 %)
    final binNear = 1 + 0.35 * _progress;
    final squash = _completing
        ? math.sin(((t - 0.45) / 0.25).clamp(0.0, 1.0) * math.pi) * 0.22
        : 0.0;
    final shakePhase = ((t - 0.6) / 0.4).clamp(0.0, 1.0);
    final shake = math.sin(shakePhase * math.pi * 6) * (1 - shakePhase) * 0.28;
    final binScale = _completing ? 1.35 : binNear;

    return LayoutBuilder(
      builder: (context, constraints) {
        _maxDx = math.max(1, constraints.maxWidth - _thumb - _padding * 2);

        // Toda la pista es arrastrable (no hace falta acertar en el círculo).
        // Las piezas llevan clave y siempre están en el árbol: si aparecieran
        // o desaparecieran durante el arrastre, Flutter recrearía la base de
        // datos y se perdería el gesto (el fallo de «se queda pegada»).
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: Container(
            height: _height,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                danger.withValues(
                  alpha: 0.06 + 0.10 * _progress + 0.12 * squash * 4,
                ),
                Theme.of(context).cardColor,
              ),
              borderRadius: BorderRadius.circular(_height / 2),
              border: Border.all(color: danger.withValues(alpha: 0.35)),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Texto guía (se desvanece al arrastrar)
                Center(
                  key: const ValueKey('hint'),
                  child: Opacity(
                    opacity: _completing
                        ? 0
                        : (1 - _progress * 1.6).clamp(0.0, 1.0),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _thumb),
                      child: Text(
                        context.l10n.trashSlideDrag,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                // «Suelta para borrar» en la zona final (siempre presente)
                Positioned(
                  key: const ValueKey('release'),
                  left: _padding + 8,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 120),
                    opacity: near && !_completing ? 1 : 0,
                    child: Text(
                      context.l10n.trashSlideRelease,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: danger,
                      ),
                    ),
                  ),
                ),
                // Papelera
                Positioned(
                  key: const ValueKey('bin'),
                  right: _padding,
                  child: SizedBox(
                    width: _thumb,
                    height: _thumb,
                    child: Transform.rotate(
                      angle: shake,
                      child: Transform.scale(
                        scaleX: binScale * (1 + squash),
                        scaleY: binScale * (1 - squash),
                        child: Icon(
                          near || _completing
                              ? Icons.delete
                              : Icons.delete_outline,
                          size: 32,
                          color: danger,
                        ),
                      ),
                    ),
                  ),
                ),
                // Base de datos
                Positioned(
                  key: const ValueKey('thumb'),
                  left: _padding + flyX,
                  child: Opacity(
                    opacity: flyOpacity,
                    child: Transform.translate(
                      offset: Offset(0, flyY),
                      child: Transform.scale(
                        scale: flyScale,
                        child: Container(
                          key: SlideToTrash.thumbKey,
                          width: _thumb,
                          height: _thumb,
                          decoration: BoxDecoration(
                            color: danger,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.storage,
                            color: colors.onError,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
