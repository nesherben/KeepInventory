import 'package:flutter/material.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/config/app_flavor.dart';
import '../../../core/services/app_preferences.dart';
import '../../../core/services/backup_scheduler.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/local_backup_service.dart';
import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/shared_widgets/app_ui.dart';
import '../../sync/presentation/backup_permission_flow.dart';

/// Tutorial de bienvenida: carrusel de pasos que se muestra en el primer
/// arranque y que se puede volver a abrir desde el menú lateral.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialStep {
  const _TutorialStep(
    this.icon,
    this.title,
    this.body, {
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;

  /// Botón opcional bajo el texto (p. ej. activar la copia diaria).
  final String? actionLabel;
  final VoidCallback? onAction;
}

class _TutorialScreenState extends State<TutorialScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_TutorialStep> _steps(BuildContext context) {
    final l10n = context.l10n;
    return [
      _TutorialStep(
        Icons.storefront,
        l10n.tutorialWelcomeTitle,
        l10n.tutorialWelcomeBody,
      ),
      // Recorrido básico y dónde están las guías de cada pantalla (CORE-038)
      _TutorialStep(
        Icons.inventory_2_outlined,
        l10n.tutorialFlowTitle,
        l10n.tutorialFlowBody,
      ),
      _TutorialStep(
        Icons.backup_outlined,
        l10n.tutorialBackupTitle,
        AppFlavor.isPlay
            ? l10n.tutorialBackupBodyPlay
            : l10n.tutorialBackupBodyNoDrive,
        actionLabel: l10n.tutorialBackupAction,
        onAction: _enableDailyBackup,
      ),
    ];
  }

  /// Activa la copia diaria desde el tutorial (pide el permiso de archivos).
  Future<void> _enableDailyBackup() async {
    final result = await BackupPermissionFlow.ensure(context);
    if (!mounted || result == BackupPermissionResult.declined) return;
    await AppPreferences.setAutoBackupEnabled(true);
    await BackupScheduler.schedule();
    // Aún no hay datos: la primera copia se hará cuando los haya
    final backup = await LocalBackupService.createBackup();
    if (!mounted) return;
    if (backup.status == LocalBackupStatus.created) {
      AppAlerts.showSuccess(context, context.l10n.backupNowDone);
    } else {
      // Sin datos todavía: queda activada para cuando los haya
      AppAlerts.showInfo(context, context.l10n.backupAutoTitle);
    }
  }

  /// Marca el tutorial como visto y vuelve atrás; si es el primer arranque
  /// (no hay pantalla debajo) va al panel principal.
  Future<void> _finish() async {
    await AppPreferences.markTutorialSeen();
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed('/');
    }
  }

  void _goTo(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final steps = _steps(context);
    final isLast = _page == steps.length - 1;
    final colors = Theme.of(context).colorScheme;
    final pagePadding = AppSpacing.page(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: AnimatedOpacity(
                    opacity: isLast ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(
                      onPressed: isLast
                          ? null
                          : () {
                              FeedbackService.tap();
                              _finish();
                            },
                      child: Text(context.l10n.tutorialSkip),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: steps.length,
                  onPageChanged: (page) {
                    FeedbackService.select();
                    setState(() => _page = page);
                  },
                  itemBuilder: (context, index) => _StepPage(
                    step: steps[index],
                    padding: pagePadding,
                    active: index == _page,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < steps.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _page ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? colors.primary
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  pagePadding,
                  0,
                  pagePadding,
                  AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    if (_page > 0)
                      TextButton(
                        onPressed: () => _goTo(_page - 1),
                        child: Text(context.l10n.tutorialBack),
                      ),
                    const Spacer(),
                    FilledButton(
                      onPressed: isLast
                          ? () {
                              FeedbackService.success();
                              _finish();
                            }
                          : () => _goTo(_page + 1),
                      child: Text(
                        isLast
                            ? context.l10n.tutorialStart
                            : context.l10n.tutorialNext,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepPage extends StatefulWidget {
  const _StepPage({
    required this.step,
    required this.padding,
    required this.active,
  });

  final _TutorialStep step;
  final double padding;

  /// Página a la vista: al llegar a ella sus piezas entran escalonadas.
  final bool active;

  @override
  State<_StepPage> createState() => _StepPageState();
}

class _StepPageState extends State<_StepPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _play();
  }

  @override
  void didUpdateWidget(_StepPage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _play();
  }

  void _play() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _enter.value = 1;
      } else {
        _enter.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  /// Pieza [order] (0 icono, 1 título, 2 texto, 3 botón): sube y aparece
  /// un poco después que la anterior.
  Widget _piece(int order, Widget child) {
    final start = order * 0.14;
    final curve = CurvedAnimation(
      parent: _enter,
      curve: Interval(
        start,
        (start + 0.5).clamp(0, 1),
        curve: Curves.easeOutCubic,
      ),
    );
    return AnimatedBuilder(
      animation: curve,
      child: child,
      builder: (context, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - curve.value)),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final padding = widget.padding;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: padding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // El icono salta al llegar a la página
              AnimatedBuilder(
                animation: _enter,
                builder: (context, child) {
                  final t = Curves.easeOutBack.transform(
                    const Interval(0, 0.55).transform(_enter.value),
                  );
                  return Opacity(
                    opacity: t.clamp(0, 1),
                    child: Transform.scale(scale: 0.5 + 0.5 * t, child: child),
                  );
                },
                child: IconBadge(step.icon, size: 56),
              ),
              const SizedBox(height: AppSpacing.xl),
              _piece(
                1,
                Text(
                  step.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _piece(
                2,
                Text(
                  step.body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
              if (step.actionLabel != null) ...[
                const SizedBox(height: AppSpacing.xl),
                _piece(
                  3,
                  FilledButton.tonalIcon(
                    onPressed: step.onAction,
                    icon: const Icon(Icons.backup_outlined),
                    label: Text(step.actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
