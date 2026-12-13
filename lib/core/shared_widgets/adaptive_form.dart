import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import 'app_ui.dart';
import 'origin_transition.dart';
import 'select_all_on_focus.dart';

import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

/// Margen inferior para lo que se pinta pegado al borde de abajo: lo que
/// ocupe más, el teclado o la barra de navegación de Android (con la app
/// dibujada de borde a borde, la barra puede tapar los botones).
double bottomSafeInset(BuildContext context) {
  final keyboard = MediaQuery.viewInsetsOf(context).bottom;
  final navBar = MediaQuery.viewPaddingOf(context).bottom;
  return keyboard > navBar ? keyboard : navBar;
}

/// Cómo se presenta un formulario según la pantalla.
enum AdaptiveFormMode {
  /// Móvil: panel desde abajo a pantalla completa, con píldora para cerrar.
  sheet,

  /// Tablet apaisada: panel lateral desde la derecha (la lista sigue a la
  /// vista a la izquierda).
  side,

  /// Tablet vertical: diálogo centrado con letra y campos más grandes.
  dialog,
}

/// Formularios adaptados al dispositivo (ver [AdaptiveFormMode]).
abstract final class AdaptiveForm {
  /// Por debajo de este ancho: panel desde abajo.
  static const double sheetBreakpoint = 600;

  /// A partir de este ancho y en horizontal: panel lateral.
  static const double sideBreakpoint = 900;
  static const double sideWidth = 480;

  static AdaptiveFormMode modeOf(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width < sheetBreakpoint) return AdaptiveFormMode.sheet;
    if (size.width >= sideBreakpoint && size.width > size.height) {
      return AdaptiveFormMode.side;
    }
    return AdaptiveFormMode.dialog;
  }

  static bool isSheet(BuildContext context) =>
      modeOf(context) == AdaptiveFormMode.sheet;

  /// Paneles (móvil y lateral): campos en una sola columna.
  static bool isSingleColumn(BuildContext context) =>
      modeOf(context) != AdaptiveFormMode.dialog;

  /// Abre [builder] como panel inferior, panel lateral o diálogo. Con
  /// [origin] (la clave del botón de añadir) crece desde ese botón (CORE-027);
  /// el resultado final es el mismo.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    GlobalKey? origin,
  }) {
    switch (modeOf(context)) {
      case AdaptiveFormMode.sheet:
        if (origin != null) return _showSheetFrom<T>(context, origin, builder);
        return showModalBottomSheet<T>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          // El arrastre de Flutter cierra con Navigator.pop y se salta la
          // pregunta de descartar cambios (CORE-021): la píldora y el arrastre
          // los pinta AdaptiveFormScaffold y cierran con maybePop
          enableDrag: false,
          builder: builder,
        );
      case AdaptiveFormMode.side:
        if (origin != null) {
          return Navigator.of(context, rootNavigator: true).push<T>(
            OriginDialogRoute<T>(
              context: context,
              origin: origin,
              barrierColor: Colors.black26,
              pageBuilder: (context) => _sidePanel(context, builder),
            ),
          );
        }
        return showGeneralDialog<T>(
          context: context,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: Colors.black26,
          transitionDuration: const Duration(milliseconds: 250),
          pageBuilder: (context, _, _) => _sidePanel(context, builder),
          transitionBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          ),
        );
      case AdaptiveFormMode.dialog:
        return showAppDialog<T>(
          context: context,
          builder: builder,
          origin: origin,
        );
    }
  }

  static Widget _sidePanel(BuildContext context, WidgetBuilder builder) =>
      Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: sideWidth,
          height: double.infinity,
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(AppRadius.xl),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(left: false, child: builder(context)),
          ),
        ),
      );

  /// Panel inferior que crece desde [origin]. `showModalBottomSheet` siempre
  /// desliza desde abajo, así que aquí se coloca a mano con el mismo tema.
  static Future<T?> _showSheetFrom<T>(
    BuildContext context,
    GlobalKey origin,
    WidgetBuilder builder,
  ) {
    final navigator = Navigator.of(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final sheet = Theme.of(context).bottomSheetTheme;
    return navigator.push<T>(
      OriginDialogRoute<T>(
        context: context,
        origin: origin,
        barrierColor: sheet.modalBarrierColor ?? Colors.black54,
        pageBuilder: (context) => themes.wrap(
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: double.infinity,
                child: Material(
                  color:
                      sheet.modalBackgroundColor ??
                      sheet.backgroundColor ??
                      Theme.of(context).colorScheme.surfaceContainerLow,
                  shape: sheet.shape,
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Estructura común de un formulario: título, contenido con scroll y
/// acciones (Cancelar / Guardar). Se pinta según [AdaptiveForm.modeOf].
class AdaptiveFormScaffold extends StatelessWidget {
  const AdaptiveFormScaffold({
    super.key,
    required this.title,
    required this.child,
    required this.actions,
    this.dialogWidth = 600,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final double dialogWidth;

  @override
  Widget build(BuildContext context) {
    // Los campos numéricos de cualquier formulario seleccionan su valor al
    // ganar el foco (escribir encima sin borrar)
    return SelectAllOnFocus(
      child: switch (AdaptiveForm.modeOf(context)) {
        AdaptiveFormMode.sheet => _DraggableSheet(
          child: _buildPanel(context, side: false),
        ),
        AdaptiveFormMode.side => _buildPanel(context, side: true),
        AdaptiveFormMode.dialog => _buildDialog(context),
      },
    );
  }

  /// Panel (inferior o lateral): título arriba, contenido con scroll y
  /// botones fijos abajo, por encima del teclado.
  Widget _buildPanel(BuildContext context, {required bool side}) {
    final theme = Theme.of(context);
    // El lateral ya va dentro de un SafeArea; el inferior no protege abajo
    final bottom = side
        ? MediaQuery.viewInsetsOf(context).bottom
        : bottomSafeInset(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final available =
            (constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : MediaQuery.sizeOf(context).height) -
            bottom;
        final body = Column(
          // Panel inferior: se ajusta al contenido (un formulario corto no
          // ocupa toda la pantalla) y solo crece, con scroll, si es largo.
          // El lateral sí ocupa toda la altura.
          mainAxisSize: side ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, side ? 12 : 0, 8, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                  // El lateral no tiene píldora: botón de cerrar
                  if (side)
                    IconButton(
                      tooltip: context.l10n.cancel,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                ],
              ),
            ),
            Flexible(
              fit: side ? FlexFit.tight : FlexFit.loose,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, AppSpacing.lg),
                child: child,
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              // Si no caben en una fila (letra grande) se apilan, como en los
              // diálogos
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: AppSpacing.sm,
                children: actions,
              ),
            ),
          ],
        );
        return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: side
              ? SizedBox(height: available, child: body)
              : ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: available),
                  child: body,
                ),
        );
      },
    );
  }

  Widget _buildDialog(BuildContext context) {
    final theme = Theme.of(context);
    // Tablet vertical: letra y campos más grandes para leer bien de un vistazo
    final bigger = theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        bodyLarge: theme.textTheme.bodyLarge?.copyWith(fontSize: 18),
        titleMedium: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
      ),
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
      ),
    );
    return Theme(
      data: bigger,
      child: AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: dialogWidth,
          child: SingleChildScrollView(child: child),
        ),
        actions: actions,
      ),
    );
  }
}

/// Panel inferior con píldora: se arrastra con el dedo y, al soltarlo lo
/// bastante abajo, intenta cerrar con `maybePop` (así pasa por la pregunta de
/// descartar cambios); si el formulario no se cierra, vuelve a su sitio.
class _DraggableSheet extends StatefulWidget {
  const _DraggableSheet({required this.child});

  final Widget child;

  @override
  State<_DraggableSheet> createState() => _DraggableSheetState();
}

class _DraggableSheetState extends State<_DraggableSheet>
    with SingleTickerProviderStateMixin {
  /// Desplazamiento hacia abajo mientras se arrastra (en píxeles).
  late final AnimationController _offset = AnimationController(
    vsync: this,
    lowerBound: 0,
    upperBound: double.infinity,
    value: 0,
  );

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _offset.value = (_offset.value + details.delta.dy).clamp(
      0.0,
      double.infinity,
    );
  }

  Future<void> _onDragEnd(DragEndDetails details) async {
    final height = context.size?.height ?? 400;
    final fling = (details.primaryVelocity ?? 0) > 700;
    if (fling || _offset.value > height * 0.3) {
      await _close();
    } else {
      _settle();
    }
  }

  Future<void> _close() async {
    final route = ModalRoute.of(context);
    await Navigator.maybePop(context);
    // Sigue abierto (p. ej. «Seguir editando»): vuelve a su sitio
    if (mounted && (route?.isActive ?? false)) _settle();
  }

  void _settle() => _offset.animateTo(
    0,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _offset,
      builder: (context, child) =>
          Transform.translate(offset: Offset(0, _offset.value), child: child),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
            onTap: _close,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: _onDragUpdate,
              onVerticalDragEnd: _onDragEnd,
              child: SizedBox(
                height: 48,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Flexible(child: widget.child),
        ],
      ),
    );
  }
}
