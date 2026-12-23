import 'package:keepinventory/core/shared_widgets/coach_marks.dart';
import 'package:keepinventory/core/shared_widgets/app_back_scope.dart';
import 'package:flutter/material.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

import 'core/config/app_flavor.dart';
import 'core/database/database_helper.dart';
import 'core/services/local_backup_service.dart';
import 'core/services/snapshot_relay.dart';
import 'core/services/update_download_service.dart';
import 'core/services/app_preferences.dart';
import 'core/services/backup_coordinator.dart';
import 'core/services/backup_scheduler.dart';
import 'core/services/backup_validator.dart';
import 'core/services/image_migration_service.dart';
import 'core/services/restore_guard.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_locale_resolution.dart';

import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/inventory/presentation/inventory_screen.dart';
import 'features/packs/presentation/packs_screen.dart';
import 'features/promotions/presentation/promotions_screen.dart';
import 'features/sales/presentation/history_screen.dart';
import 'features/history/presentation/history_screen.dart';
import 'features/sales/presentation/sales_screen.dart';

// 💡 Importamos el Drawer para acceder a su ValueNotifier del tema
import 'core/shared_widgets/app_alerts.dart';
import 'core/shared_widgets/app_drawer.dart';
import 'core/shared_widgets/app_side_rail.dart';
import 'core/shared_widgets/app_text_scale.dart';
import 'core/shared_widgets/app_dialogs.dart';
import 'core/shared_widgets/app_ui.dart';
import 'core/shared_widgets/startup_error_app.dart';
import 'core/shared_widgets/system_bars.dart';
import 'features/export/presentation/export_screen.dart';
import 'features/sync/presentation/data_management_screen.dart';
import 'features/sync/presentation/first_run_restore_screen.dart';
import 'features/tutorial/presentation/tutorial_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _start();
}

/// Prepara la app y la abre. Si algo falla se ve el error con «Reintentar»,
/// en vez de quedarse para siempre en la portada (CORE-034).
Future<void> _start() async {
  final bool firstRun;
  var rolledBack = false;
  try {
    firstRun = await _prepareWatched(onRolledBack: () => rolledBack = true);
  } catch (e, stack) {
    reportLoadError(e, stack);
    runApp(const StartupErrorApp(onRetry: _start));
    return;
  }
  runApp(KeepInventoryApp(firstRun: firstRun, rolledBack: rolledBack));
  BackupCoordinator.onAppStarted();
}

/// Arranque vigilado tras restaurar una copia (BKP-018): si la BD nueva no
/// abre o no se lee entera, se vuelve sola a los datos de antes. Sin marca de
/// vigilancia es un arranque normal y no se toca nada.
Future<bool> _prepareWatched({required void Function() onRolledBack}) async {
  var watched = false;
  try {
    watched = await RestoreGuard.isArmed();
  } catch (e) {
    debugPrint('No se pudo leer la marca de vigilancia: $e');
  }
  if (!watched) return _prepare();
  try {
    final firstRun = await _prepare();
    await RestoreGuard.verifyLive(await DatabaseHelper.instance.database);
    await RestoreGuard.disarm();
    return firstRun;
  } catch (e, stack) {
    reportLoadError(e, stack);
    // Si esto también falla, se ve la pantalla de error (CORE-034)
    await RestoreGuard.rollBack();
    onRolledBack();
    return _prepare();
  }
}

/// Todo lo que hace falta antes de la interfaz. Devuelve si hay que ofrecer
/// restaurar una copia.
Future<bool> _prepare() async {
  // 1. Forzamos la inicialización de la base de datos
  await DatabaseHelper.instance.database;
  // Desde aquí la tarea de las 00:00 le pide la copia a la app (BKP-001)
  SnapshotRelay.serve(LocalBackupService.snapshot);

  // 2. Ejecutamos el script de migración de imágenes. Si falla, las fotos
  // siguen en su archivo: no impide abrir la app
  try {
    await ImageMigrationService.migrateImagesToDb();
  } catch (e, stack) {
    reportLoadError(e, stack);
  }

  // 3. 💡 Cargamos el tema guardado antes de arrancar la interfaz
  await AppDrawer.loadSavedTheme();
  await AppPreferences.load();

  // 4. Copia automática: tarea de las 00:00 y decisión de primer arranque
  await BackupScheduler.initialize();
  // Instalación nueva (sin tutorial visto y BD vacía): se ofrece restaurar
  return !AppPreferences.tutorialSeen &&
      !await BackupValidator.currentDatabaseHasData();
}

class KeepInventoryApp extends StatefulWidget {
  const KeepInventoryApp({
    super.key,
    this.firstRun = false,
    this.rolledBack = false,
  });

  /// Abre la pantalla de "¿Tienes una copia?" antes del tutorial.
  final bool firstRun;

  /// La copia restaurada no arrancaba y se volvió a los datos de antes: se
  /// avisa al abrir (BKP-018).
  final bool rolledBack;

  @override
  State<KeepInventoryApp> createState() => _KeepInventoryAppState();
}

class _KeepInventoryAppState extends State<KeepInventoryApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AppFlavor.hasSelfUpdater) _watchUpdate();
    if (widget.rolledBack) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showRolledBack());
    }
  }

  /// Recupera la descarga de la actualización y avisa, en la pantalla en la que
  /// se esté, cuando termine (CORE-011).
  Future<void> _watchUpdate() async {
    await UpdateDownloadService.restore();
    if (!mounted) return;
    _lastUpdatePhase = UpdateDownloadService.state.value.phase;
    UpdateDownloadService.state.addListener(_onUpdateChanged);
  }

  UpdateDownloadPhase _lastUpdatePhase = UpdateDownloadPhase.idle;

  void _onUpdateChanged() {
    final phase = UpdateDownloadService.state.value.phase;
    if (phase == _lastUpdatePhase) return;
    _lastUpdatePhase = phase;
    final context = appNavigatorKey.currentContext;
    if (context == null) return;
    if (phase == UpdateDownloadPhase.ready) {
      AppAlerts.showInfo(context, context.l10n.updateReadyToast);
    } else if (phase == UpdateDownloadPhase.failed) {
      AppAlerts.showError(context, context.l10n.updateDownloadError);
    }
  }

  void _showRolledBack() {
    final context = appNavigatorKey.currentContext;
    if (context == null) return;
    showAppDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.settings_backup_restore),
        title: Text(context.l10n.restoreRolledBackTitle),
        content: Text(context.l10n.restoreRolledBackMessage),
        actions: [
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.understood),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    UpdateDownloadService.state.removeListener(_onUpdateChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Con una guía abierta, Atrás la cierra (CORE-025). Este observador se
  // registra antes que el de MaterialApp, así que se consulta primero
  @override
  Future<bool> didPopRoute() async {
    if (!CoachMarks.isShowing) return false;
    CoachMarks.dismissAll();
    return true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Copia silenciosa al pasar a segundo plano; al volver, se relee el estado
    if (state == AppLifecycleState.paused) {
      BackupCoordinator.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      BackupCoordinator.onAppStarted();
    }
  }

  @override
  Widget build(BuildContext context) {
    // 💡 Envolvemos la app en un ValueListenableBuilder para escuchar los toques del huevo de pascua
    return ValueListenableBuilder<Color?>(
      valueListenable: AppDrawer.customThemeNotifier,
      builder: (context, customColor, child) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: AppPreferences.themeMode,
          builder: (context, themeMode, _) => DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) {
              // En Play: el color del ciclo tiene prioridad, si no el dinámico
              // del sistema (Android 12+). En GitHub, siempre el por defecto.
              final effectiveLightPrimary = AppTheme.effectivePrimary(
                custom: customColor,
                dynamic: lightDynamic?.primary,
              );
              // En oscuro, la variante suave del mismo color elegido
              final effectiveDarkPrimary = AppTheme.effectivePrimary(
                custom: customColor == null
                    ? null
                    : AppDrawer.colorForKey(
                        AppDrawer.currentThemeKey,
                        dark: true,
                      ),
                dynamic: darkDynamic?.primary,
              );

              return MaterialApp(
                // Nombre en la lista de apps recientes, igual que bajo el icono
                title: AppFlavor.isPlayBuild
                    ? 'KeepInventory'
                    : 'KeepInventory Free',
                debugShowCheckedModeBanner: false,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                // Idioma del dispositivo (por orden de preferencia); si no hay
                // traducción, inglés
                localeListResolutionCallback: resolveAppLocaleList,
                theme: AppTheme.light(dynamicPrimary: effectiveLightPrimary),
                darkTheme: AppTheme.dark(dynamicPrimary: effectiveDarkPrimary),
                // Claro/oscuro elegible en Ajustes solo en Play (CORE-007)
                themeMode: AppFlavor.hasThemeColors
                    ? themeMode
                    : ThemeMode.system,
                navigatorKey: appNavigatorKey,
                navigatorObservers: [appRouteObserver],
                // En tablet, barra lateral fija con los iconos de las secciones
                builder: (context, child) => SystemBars(
                  child: AppTextScale(child: AppShell(child: child!)),
                ),
                // El primer arranque abre el tutorial de bienvenida
                initialRoute: widget.firstRun
                    ? '/first-run'
                    : AppPreferences.tutorialSeen
                    ? '/'
                    : '/tutorial',
                routes: {
                  '/': (context) => const AppBackScope(
                    isHome: true,
                    child: DashboardScreen(),
                  ),
                  '/inventory': (context) => const InventoryScreen(),
                  '/sales': (context) => const SalesScreen(),
                  // Desde el balance llega la feria o el día (DASH-018)
                  '/history': (context) => AppBackScope(
                    child: HistoryScreen(
                      initialGroup:
                          ModalRoute.of(context)?.settings.arguments as String?,
                    ),
                  ),
                  '/changes': (context) =>
                      const AppBackScope(child: HistoryChangesScreen()),
                  '/promotions': (context) =>
                      const AppBackScope(child: PromotionsScreen()),
                  '/packs': (context) =>
                      const AppBackScope(child: PacksScreen()),
                  // Documentos desde el menú: con ☰ y gesto (EXP-001)
                  ExportScreen.routeName: (context) =>
                      const AppBackScope(child: ExportScreen(fromMenu: true)),
                  '/data-management': (context) =>
                      const AppBackScope(child: DataManagementScreen()),
                  '/tutorial': (context) => const TutorialScreen(),
                  '/first-run': (context) => const FirstRunRestoreScreen(),
                },
              );
            },
          ),
        );
      },
    );
  }
}
