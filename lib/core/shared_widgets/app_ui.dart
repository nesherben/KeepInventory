import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../services/feedback_service.dart';
import '../theme/app_colors.dart';

/// Medidas del sistema visual de la app. Úsalas en vez de números sueltos
/// para que todas las pantallas compartan el mismo estilo.
abstract final class AppRadius {
  /// Chips, swatches, barras pequeñas.
  static const double sm = 8;

  /// Botones, campos de texto, tiles internos.
  static const double md = 12;

  /// Tarjetas.
  static const double lg = 16;

  /// Diálogos, hojas inferiores, tarjeta principal.
  static const double xl = 20;
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  /// Margen exterior de pantalla según el ancho.
  static double page(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600 ? 24 : 16;

  /// [padding] más el hueco de la barra de navegación del sistema: la app se
  /// dibuja por debajo de ella (edge-to-edge) y una lista con margen propio
  /// no lo suma sola, así que lo último quedaría tapado por los botones.
  static EdgeInsets navSafe(BuildContext context, EdgeInsets padding) =>
      padding.copyWith(
        bottom: padding.bottom + MediaQuery.viewPaddingOf(context).bottom,
      );
}

/// Tarjeta plana con borde fino (sin sombra). Opcionalmente pulsable y con
/// estado "seleccionado" (fondo y borde del color primario).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.borderColor,
    this.color,
    this.radius = AppRadius.lg,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final Color? borderColor;
  final Color? color;
  final double radius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: selected
            ? colors.primary.withValues(alpha: 0.4)
            : borderColor ?? theme.dividerColor,
      ),
    );

    final pressable = onTap != null || onLongPress != null;
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      // Pulsable: se hunde un poco con el dedo (CORE-023)
      child: PressScale(
        enabled: pressable,
        child: Material(
          color: selected
              ? Color.alphaBlend(
                  colors.primary.withValues(alpha: 0.08),
                  theme.cardColor,
                )
              : color ?? theme.cardColor,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: onTap == null && onLongPress == null
              ? Padding(padding: padding, child: child)
              : InkWell(
                  onTap: onTap,
                  onLongPress: onLongPress,
                  child: Padding(padding: padding, child: child),
                ),
        ),
      ),
    );
  }
}

/// Título pequeño en mayúsculas para separar secciones.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing, this.padding});

  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: trailing == null
          ? label
          : Row(
              children: [
                Expanded(child: label),
                trailing!,
              ],
            ),
    );
  }
}

/// Icono dentro de un cuadrado redondeado tintado.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.color,
    this.size = 20,
    this.text,
  });

  /// Letra o texto corto junto al icono, en tinta.
  final String? text;

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: EdgeInsets.all(size * 0.4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md - 2),
      ),
      child: text == null
          ? Icon(icon, color: c, size: size)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: c, size: size),
                const SizedBox(width: 3),
                Text(
                  text!,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}

/// Cifra clave: etiqueta pequeña + valor grande (texto siempre en tinta;
/// el color de identidad va solo en el icono).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.shortValue,
    this.icon,
    this.iconColor,
    this.onTap,
    this.valueSize = 18,
  });

  final String label;
  final String value;

  /// Cifra abreviada, solo si [value] no cabe.
  final String? shortValue;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IconBadge(icon!, color: iconColor, size: 18),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FitAmount(
            value,
            short: shortValue,
            style: TextStyle(fontSize: valueSize, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

/// Opacidad de un − o + que ha llegado a su límite: casi transparente, para
/// que se vea de un vistazo que ya no hace nada (CORE-035).
const double kLimitButtonOpacity = 0.25;

/// Control compacto "− valor +" para ajustar unidades rápidamente.
/// Rojo cuando [isEmpty] (sin unidades), naranja cuando [isLow].
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.label,
    required this.onIncrement,
    this.onDecrement,
    this.onIncrementBlocked,
    this.onTapLabel,
    this.isEmpty = false,
    this.isLow = false,
    this.large = false,
  });

  final String label;

  /// Nulo = botón "+" deshabilitado (p. ej. no queda stock).
  final VoidCallback? onIncrement;

  /// Nulo = botón "−" deshabilitado.
  final VoidCallback? onDecrement;

  /// Al pulsar "+" deshabilitado, además de la sacudida (p. ej. decir qué
  /// producto falta).
  final VoidCallback? onIncrementBlocked;

  /// Tocar el número (p. ej. para escribir la cantidad exacta).
  final VoidCallback? onTapLabel;
  final bool isEmpty;
  final bool isLow;

  /// Botones y número más grandes, para donde el stock es lo principal.
  final bool large;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper>
    with SingleTickerProviderStateMixin {
  /// Alto de la zona pulsable, aunque el recuadro se dibuje más bajo.
  static const double _tapSize = 48;

  // Sacudida del número al pulsar un botón en su límite (CORE-023)
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _press(VoidCallback? action, VoidCallback? blocked) {
    if (action != null) {
      FeedbackService.tap();
      action();
      return;
    }
    // En el límite: no cambia nada, pero responde en vez de ignorar el toque
    // (con aviso propio, la vibración y el sonido los pone el aviso)
    if (blocked == null) FeedbackService.limit();
    if (!MediaQuery.disableAnimationsOf(context)) _shake.forward(from: 0);
    blocked?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = widget.isEmpty
        ? colors.error
        : widget.isLow
        ? AppColors.warningFor(Theme.of(context).brightness)
        : colors.primary;

    // Con nombre para TalkBack ("Quitar uno" / "Añadir uno"); deshabilitado
    // sigue anunciándose así aunque el toque haga la sacudida
    Widget button(
      IconData icon,
      String tooltip,
      VoidCallback? onTap, {
      VoidCallback? blocked,
    }) => Semantics(
      button: true,
      label: tooltip,
      enabled: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: PressScale(
        scale: 0.85,
        child: InkWell(
          onTap: () => _press(onTap, blocked),
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: widget.large ? _tapSize : 40,
            height: _tapSize,
            child: Icon(
              icon,
              size: widget.large ? 18 : 16,
              color: onTap == null
                  ? colors.onSurfaceVariant.withValues(
                      alpha: kLimitButtonOpacity,
                    )
                  : accent,
            ),
          ),
        ),
      ),
    );

    // El recuadro es más bajo que la zona que responde (CORE-035)
    return Stack(
      children: [
        Positioned.fill(
          top: widget.large ? 5 : 9,
          bottom: widget.large ? 5 : 9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: accent.withValues(alpha: 0.3)),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(
              Icons.remove,
              context.l10n.decreaseOneTooltip,
              widget.onDecrement,
            ),
            InkWell(
              onTap: widget.onTapLabel,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: AnimatedBuilder(
                animation: _shake,
                builder: (context, child) => Transform.translate(
                  // Tres vaivenes que se apagan: ±4 px
                  offset: Offset(
                    math.sin(_shake.value * math.pi * 6) *
                        4 *
                        (1 - _shake.value),
                    0,
                  ),
                  child: child,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: _tapSize,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: RollingNumber(
                      text: widget.label,
                      // La etiqueta es el número (o «—»): la dirección sale de él
                      value: num.tryParse(widget.label) ?? 0,
                      style: TextStyle(
                        fontSize: widget.large ? 15 : 13,
                        fontWeight: FontWeight.bold,
                        color: widget.isEmpty ? colors.error : colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            button(
              Icons.add,
              context.l10n.increaseOneTooltip,
              widget.onIncrement,
              blocked: widget.onIncrementBlocked,
            ),
          ],
        ),
      ],
    );
  }
}

/// Estado vacío: icono grande, título y mensaje opcional con acción.
class EmptyState extends StatefulWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

/// Centra el estado vacío por su icono y no por el bloque entero: con una o
/// tres líneas de texto debajo, el icono queda a la misma altura.
class _FixedIconCenter extends SingleChildRenderObjectWidget {
  const _FixedIconCenter({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFixedIconCenter();
}

class _RenderFixedIconCenter extends RenderShiftedBox {
  _RenderFixedIconCenter() : super(null);

  /// Del borde de arriba al centro del hueco: la mitad de lo que mide un
  /// estado vacío con una sola línea.
  static const double _above = 80;

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(
        Size(
          constraints.hasBoundedWidth ? constraints.maxWidth : child.width,
          constraints.hasBoundedHeight ? constraints.maxHeight : child.height,
        ),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(constraints, child!.getDryLayout(constraints.loosen()));

  @override
  void performLayout() {
    child!.layout(constraints.loosen(), parentUsesSize: true);
    final inner = child!.size;
    size = _sizeFor(constraints, inner);
    // En un hueco bajo sube lo justo para que el texto no se salga
    final room = math.max(0.0, size.height - inner.height);
    (child!.parentData! as BoxParentData).offset = Offset(
      (size.width - inner.width) / 2,
      (size.height / 2 - _above).clamp(0.0, room),
    );
  }
}

/// Al aparecer o al cambiar de icono (otra pestaña), el icono salta y el texto
/// sube detrás (CORE-023).
class _EmptyStateState extends State<EmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _play();
    });
  }

  @override
  void didUpdateWidget(EmptyState oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Promociones y Combos comparten hueco: sin esto, al pasar de una a otra
    // solo cambiaría el dibujo. Si solo cambia el texto (al buscar), quieto
    if (oldWidget.icon != widget.icon) _play();
  }

  void _play() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Widget _rise(double start, Widget child) {
    final t = CurvedAnimation(
      parent: _enter,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: t,
      child: child,
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t.value)),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.icon;
    final title = widget.title;
    final message = widget.message;
    final action = widget.action;
    final colors = Theme.of(context).colorScheme;
    return _FixedIconCenter(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: CurvedAnimation(
                parent: _enter,
                curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: colors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _rise(
              0.25,
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _rise(
                0.35,
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _rise(0.45, action),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error al leer los datos de una pantalla, en lugar del contenido
/// (CORE-032): nunca ceros ni un indicador de carga sin fin.
class LoadErrorState extends StatelessWidget {
  const LoadErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.sync_problem,
    title: context.l10n.loadErrorTitle,
    message: context.l10n.loadErrorMessage,
    action: FilledButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh),
      label: Text(context.l10n.retry),
    ),
  );
}

/// Registra un fallo de lectura ya mostrado al usuario: pasa por
/// `FlutterError` como los no controlados, para no perder el diagnóstico.
void reportLoadError(Object error, StackTrace stack) =>
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'keepinventory',
        context: ErrorDescription('al cargar los datos de una pantalla'),
      ),
    );

/// Marco de selección estilo consola (CORE-023): cuando [selected] pasa a
/// true, el borde pulsa suavemente unos 2 s y luego queda fijo. Sin
/// animación en reposo (no gasta batería).
class SelectionGlow extends StatefulWidget {
  const SelectionGlow({
    super.key,
    required this.selected,
    required this.child,
    this.borderRadius = AppRadius.md,
    this.color,
  });

  final bool selected;
  final Widget child;
  final double borderRadius;

  /// Por defecto el color principal del tema.
  final Color? color;

  @override
  State<SelectionGlow> createState() => _SelectionGlowState();
}

class _SelectionGlowState extends State<SelectionGlow>
    with SingleTickerProviderStateMixin {
  static const _pulses = 2;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000 * _pulses),
  );

  @override
  void initState() {
    super.initState();
    if (widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  @override
  void didUpdateWidget(SelectionGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _start();
    if (!widget.selected) _pulse.stop();
  }

  void _start() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    _pulse.forward(from: 0);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        // Opacidad del borde: 0,55 fijo; durante el pulso oscila 0,25–1
        final t = _pulse.isAnimating ? _pulse.value : 1.0;
        final wave = (1 - math.cos(t * math.pi * 2 * _pulses)) / 2;
        final alpha = _pulse.isAnimating ? 0.25 + 0.75 * (1 - wave) : 0.55;
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: widget.selected
                  ? color.withValues(alpha: alpha)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Check de acción completada (SALES-018): aparece con un pequeño rebote
/// sobre la pantalla y se va solo en menos de 1 s. No bloquea los toques.
abstract final class SuccessBurst {
  static const visibleFor = Duration(milliseconds: 850);

  static void show(BuildContext context) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: Center(child: _SuccessCheck(reduceMotion: reduce)),
      ),
    );
    overlay.insert(entry);
    Future<void>.delayed(visibleFor, () {
      if (entry.mounted) entry.remove();
    });
  }
}

class _SuccessCheck extends StatelessWidget {
  const _SuccessCheck({required this.reduceMotion});

  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // 0–0,35: aparece con rebote; 0,35–0,76: quieto; 0,76–1: se desvanece
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: SuccessBurst.visibleFor,
      builder: (context, t, child) {
        final grow = (t / 0.35).clamp(0.0, 1.0);
        final scale = reduceMotion ? 1.0 : Curves.easeOutBack.transform(grow);
        final opacity = t < 0.76
            ? 1.0
            : (1 - (t - 0.76) / 0.24).clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: colors.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, size: 60, color: colors.onPrimary),
      ),
    );
  }
}

/// Hace que algo pulsable «pese» (CORE-023): se hunde a [scale] mientras
/// hay un dedo encima y rebota al soltar. Usa un [Listener], así que no
/// compite con los gestos de debajo ni retrasa el toque.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.96,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  // Sin límites: el rebote pasa un poco de 1 y vuelve
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
  );

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  // `mounted`: al soltar, el dedo avisa aunque el toque ya lo haya quitado de
  // la pantalla
  bool get _animate =>
      mounted && widget.enabled && !MediaQuery.disableAnimationsOf(context);

  void _down(PointerDownEvent _) {
    if (!_animate) return;
    _press.animateTo(
      1,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
    );
  }

  void _up(PointerEvent _) {
    if (!_animate) return;
    _press.animateTo(
      0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: AnimatedBuilder(
        animation: _press,
        builder: (context, child) => Transform.scale(
          scale: 1 - (1 - widget.scale) * _press.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Número que rueda al cambiar (CORE-023, SALES-019): el nuevo entra desde
/// abajo si [value] sube y desde arriba si baja. [text] es lo que se pinta
/// (ya formateado: «3», «12,50 €»…).
class RollingNumber extends StatefulWidget {
  const RollingNumber({
    super.key,
    required this.text,
    required this.value,
    this.style,
    this.textAlign,
  });

  final String text;
  final num value;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber> {
  bool _up = true;

  @override
  void didUpdateWidget(RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _up = widget.value > oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(
      widget.text,
      key: ValueKey(widget.text),
      style: widget.style,
      textAlign: widget.textAlign,
    );
    if (MediaQuery.disableAnimationsOf(context)) return text;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.center,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(widget.text);
          // Entra desde abajo al subir (desde arriba al bajar); el anterior
          // sale por el lado contrario
          final from = Offset(0, (_up ? 0.6 : -0.6) * (incoming ? 1 : -1));
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(begin: from, end: Offset.zero).animate(animation),
              child: child,
            ),
          );
        },
        child: text,
      ),
    );
  }
}

/// Cifra que se muestra entera siempre que quepa en su hueco; solo si se
/// cortaría pasa a [short] («1,25 mill €», CORE-037) y, si ni así cabe, se
/// reduce. Necesita un ancho limitado (dentro de un `Expanded`, una tarjeta…).
class FitAmount extends StatelessWidget {
  const FitAmount(
    this.full, {
    super.key,
    this.short,
    this.style,
    this.alignment = AlignmentDirectional.centerStart,
    this.builder,
  });

  final String full;
  final String? short;
  final TextStyle? style;
  final AlignmentGeometry alignment;

  /// Para pintarla de otra forma (p. ej. contando); recibe si va abreviada.
  final Widget Function(bool abbreviated)? builder;

  /// Ancho de [text] en una línea tal como lo pinta un `Text` en [context].
  static double widthOf(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      // Con el estilo heredado (espaciado incluido), como lo pinta `Text`
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final abbreviated =
          short != null && widthOf(context, full, style) > box.maxWidth;
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child:
            builder?.call(abbreviated) ??
            AmountText(abbreviated ? short! : full, style: style),
      );
    },
  );
}

/// Texto de un importe que, al pasar de cifra a oculto («•••») o al revés
/// (modo privacidad, DASH-005), funde una en otra con un leve desplazamiento
/// en vez de cambiar de golpe. Otros cambios de texto son inmediatos.
class AmountText extends StatelessWidget {
  const AmountText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final AlignmentGeometry alignment;

  static bool _masked(String text) => text.contains('•');

  @override
  Widget build(BuildContext context) {
    final masked = _masked(text);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      transitionBuilder: (child, animation) {
        // El que entra sube desde abajo; el que sale se va hacia arriba
        final entering = child.key == ValueKey(masked);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: Offset(0, entering ? 0.35 : -0.35),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        text,
        key: ValueKey(masked),
        style: style,
        textAlign: textAlign,
      ),
    );
  }
}

/// Importe que cuenta hasta su cifra (SALES-019): desde 0 al aparecer y
/// desde el valor anterior al cambiar. [format] pinta cada paso; al
/// ocultarse o mostrarse (privacidad) se funde como [AmountText].
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return AmountText(format(value), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => AmountText(format(v), style: style),
    );
  }
}

/// Da un pequeño bote cada vez que cambia [trigger] (p. ej. el contador del
/// carrito al llegarle un producto, SALES-019).
class BounceOnChange extends StatefulWidget {
  const BounceOnChange({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<BounceOnChange> createState() => _BounceOnChangeState();
}

class _BounceOnChangeState extends State<BounceOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  @override
  void didUpdateWidget(BounceOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger &&
        !MediaQuery.disableAnimationsOf(context)) {
      _bounce.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _bounce,
    builder: (context, child) => Transform.scale(
      scale: 1 + 0.22 * math.sin(math.pi * _bounce.value),
      child: child,
    ),
    child: widget.child,
  );
}

/// Entrada del contenido al cambiar de pestaña: se desliza un poco desde el
/// lado de la pestaña nueva mientras aparece (gráfico, Documentos y Ofertas).
/// [direction]: 1 si entra desde la derecha, -1 desde la izquierda.
class TabShiftTransition extends StatelessWidget {
  const TabShiftTransition({
    super.key,
    required this.animation,
    required this.direction,
    required this.child,
  });

  static const duration = Duration(milliseconds: 320);
  static const _distance = 56.0;

  final Animation<double> animation;
  final int direction;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final t = Curves.easeOutCubic.transform(animation.value);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(direction * _distance * (1 - t), 0),
          child: child,
        ),
      );
    },
    child: child,
  );
}

/// [TabShiftTransition] que se lanza sola cuando cambia [index], la posición
/// de la pestaña elegida. No se mueve al abrir la pantalla ni con «quitar
/// animaciones».
class TabShift extends StatefulWidget {
  const TabShift({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<TabShift> createState() => _TabShiftState();
}

class _TabShiftState extends State<TabShift>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shift = AnimationController(
    vsync: this,
    duration: TabShiftTransition.duration,
    value: 1,
  );
  int _direction = 1;

  @override
  void didUpdateWidget(TabShift old) {
    super.didUpdateWidget(old);
    if (widget.index == old.index) return;
    _direction = widget.index > old.index ? 1 : -1;
    if (MediaQuery.disableAnimationsOf(context)) {
      _shift.value = 1;
    } else {
      _shift.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shift.dispose();
    super.dispose();
  }

  // Recortado a su sitio: en tablet no debe pisar la columna de al lado
  @override
  Widget build(BuildContext context) => ClipRect(
    child: TabShiftTransition(
      animation: _shift,
      direction: _direction,
      child: widget.child,
    ),
  );
}

/// Una pestaña de [AppTabs]: valor, nombre e icono.
class AppTab<T> {
  const AppTab(this.value, this.label, this.icon);

  final T value;
  final String label;
  final IconData icon;
}

/// Pestañas de una pantalla (Caja, Ofertas, Documentos, gráfico de balance):
/// siempre el mismo selector segmentado a todo el ancho, con icono y nombre.
/// El sonido y la vibración al cambiar los pone cada pantalla.
class AppTabs<T> extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
    this.showIcons = true,
  });

  final List<AppTab<T>> tabs;
  final T selected;

  /// null = desactivadas (por ejemplo, mientras se genera un archivo).
  final ValueChanged<T>? onChanged;

  /// Sin iconos en pantallas muy bajas (móvil en horizontal).
  final bool showIcons;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        segments: [
          for (final tab in tabs)
            ButtonSegment(
              value: tab.value,
              icon: showIcons ? Icon(tab.icon) : null,
              // Entero aunque no quepa: «Días sueltos» se quedaba en «Días»
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(tab.label, maxLines: 1, softWrap: false),
              ),
            ),
        ],
        selected: {selected},
        onSelectionChanged: onChanged == null
            ? null
            : (values) => onChanged!(values.first),
      ),
    );
  }
}
