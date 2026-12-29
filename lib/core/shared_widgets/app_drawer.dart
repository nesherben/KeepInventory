import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit, ScrollCacheExtent;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 💡 NUEVO
import 'package:url_launcher/url_launcher.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';
import 'package:keepinventory/features/export/presentation/export_screen.dart';

import '../config/app_flavor.dart';
import 'app_alerts.dart';
import 'app_side_rail.dart';
import 'app_ui.dart';
import 'play_promo.dart';

import 'package:keepinventory/core/services/feedback_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  /// Colores de la app elegibles en Ajustes (CORE-007, solo Play).
  /// `default` = color del fondo de pantalla (Material You) o el por defecto.
  static const themeColorKeys = [
    'default',
    'blue',
    'sky',
    'teal',
    'green',
    'yellow',
    'orange',
    'brown',
    'red',
    'pink',
    'purple',
    'gray',
  ];

  /// Paleta limpia y armónica: en claro, tonos intensos que se leen sobre
  /// blanco (4,5:1); en oscuro, los mismos en luminoso. Se eligen a mano:
  /// oscurecer un pastel los dejaba embarrados (el amarillo salía oliva).
  static Color? colorForKey(String key, {bool dark = false}) => switch (key) {
    'blue' => dark ? const Color(0xFFB4C5FF) : const Color(0xFF3B5FC0),
    'sky' => dark ? const Color(0xFF8FD0EC) : const Color(0xFF0E7396),
    'teal' => dark ? const Color(0xFF86D3C4) : const Color(0xFF14776C),
    'green' => dark ? const Color(0xFFA8D597) : const Color(0xFF3F7D34),
    'yellow' => dark ? const Color(0xFFF0CF6B) : const Color(0xFF8F6A00),
    'orange' => dark ? const Color(0xFFFFB784) : const Color(0xFFB4540F),
    'brown' => dark ? const Color(0xFFE0BFA9) : const Color(0xFF80594A),
    'red' => dark ? const Color(0xFFFFB4A6) : const Color(0xFFB8473A),
    'pink' => dark ? const Color(0xFFFFB0CD) : const Color(0xFFB53C74),
    'purple' => dark ? const Color(0xFFCFBDFF) : const Color(0xFF7050BC),
    'gray' => dark ? const Color(0xFFBEC7D2) : const Color(0xFF566373),
    _ => null,
  };

  /// true mientras el inventario está vacío: la entrada Inventario parpadea
  /// con "¡Empieza añadiendo productos!". Lo actualizan Inicio e Inventario.
  static final ValueNotifier<bool> catalogEmpty = ValueNotifier(false);

  static final donateUrl = Uri.parse('https://www.paypal.me/nestor8299');
  static final repoUrl = Uri.parse(
    'https://github.com/nesherben/KeepInventory',
  );

  /// Incidencias del repositorio público, para informar de un problema
  /// (solo en la versión de GitHub, CORE-041).
  static final issuesUrl = Uri.parse(
    'https://github.com/nesherben/KeepInventory/issues',
  );

  /// Política de privacidad pública (Google Play exige enlazarla en la app).
  static final privacyUrl = Uri.parse(
    'https://github.com/nesherben/KeepInventory/blob/main/PRIVACY.md',
  );

  /// Abre un enlace fuera de la app; avisa si no se puede.
  static Future<void> openLink(BuildContext context, Uri url) async {
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && context.mounted) {
      AppAlerts.showError(context, context.l10n.linkOpenError);
    }
  }

  static final ValueNotifier<Color?> customThemeNotifier =
      ValueNotifier<Color?>(null);

  /// Color elegido ('default' si ninguno).
  static String currentThemeKey = 'default';

  /// Carga el color guardado antes de mostrar la interfaz.
  static Future<void> loadSavedTheme() async {
    // En GitHub el color es fijo: se ignora lo guardado (no se borra)
    if (!AppFlavor.hasThemeColors) return;
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString('selected_theme_key') ?? 'default';
    if (!themeColorKeys.contains(savedKey)) return;
    currentThemeKey = savedKey;
    customThemeNotifier.value = colorForKey(savedKey);
  }

  /// Aplica al momento y guarda el color elegido en Ajustes.
  static Future<void> setThemeColor(String key) async {
    if (!AppFlavor.hasThemeColors || !themeColorKeys.contains(key)) return;
    currentThemeKey = key;
    customThemeNotifier.value = colorForKey(key);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_theme_key', key);
  }

  static String themeName(BuildContext context, String key) => switch (key) {
    'blue' => context.l10n.themeNameBlue,
    'teal' => context.l10n.themeNameGreen,
    'purple' => context.l10n.themeNamePurple,
    'red' => context.l10n.themeNameRed,
    'sky' => context.l10n.themeNameSky,
    'green' => context.l10n.themeNameLeaf,
    'yellow' => context.l10n.themeNameYellow,
    'brown' => context.l10n.themeNameBrown,
    'pink' => context.l10n.themeNamePink,
    'gray' => context.l10n.themeNameGray,
    'orange' => context.l10n.themeNameOrange,
    _ => context.l10n.themeNameDefault,
  };

  @override
  Widget build(BuildContext context) {
    return const Drawer(
      child: SafeArea(
        // El menú hace scroll y el pie (autoría y donación) queda fijo debajo,
        // por encima de la barra de navegación del sistema
        child: AppMenu(),
      ),
    );
  }
}

/// Contenido del menú (cabecera, secciones y pie). Lo usan el menú lateral del
/// móvil y la barra fija de la tablet, que es este mismo menú plegado a solo
/// iconos: mismas secciones, mismas píldoras, mismo orden.
class AppMenu extends StatelessWidget {
  const AppMenu({
    super.key,
    this.inRail = false,
    this.expansion = 1,
    this.toggle,
  });

  /// Dentro de la barra lateral (navega con el navegador global, sin cerrar
  /// ningún menú).
  final bool inRail;

  /// 1 = desplegado; 0 = solo iconos (con tooltip) y separadores en lugar de
  /// títulos de sección. Entre medias, los botones van de un sitio al otro
  /// (CORE-015).
  final double expansion;

  /// Botón de plegar/desplegar de la barra (junto a la cabecera).
  final Widget? toggle;

  @override
  Widget build(BuildContext context) {
    if (!inRail) return _build(context, ModalRoute.of(context)?.settings.name);
    return ValueListenableBuilder<String?>(
      valueListenable: appCurrentRoute,
      builder: (context, route, _) => _build(context, route),
    );
  }

  Widget _build(BuildContext context, String? currentRoute) {
    void go(String route) {
      if (inRail) {
        if (currentRoute != route) {
          appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
            route,
            (_) => false,
          );
        }
      } else if (currentRoute == route) {
        Navigator.pop(context);
      } else {
        Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
      }
    }

    Widget item(
      String route,
      IconData icon,
      IconData selectedIcon,
      String label, {
      required String subtitle,
    }) => _NavItem(
      icon: icon,
      selectedIcon: selectedIcon,
      label: label,
      subtitle: subtitle,
      selected: currentRoute == route,
      expansion: expansion,
      onTap: () {
        if (currentRoute != route) FeedbackService.select();
        go(route);
      },
    );

    // Plegado, una raya; desplegado, el título. Se cruzan por el camino
    Widget section(String text) => Stack(
      children: [
        if (expansion < 1)
          Opacity(
            opacity: 1 - expansion,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Divider(height: 1),
            ),
          ),
        _Unfold(
          expansion: expansion,
          width: kRailExpandedWidth,
          child: SectionLabel(
            text,
            padding: const EdgeInsets.fromLTRB(28, 20, 16, 8),
          ),
        ),
      ],
    );

    final header = [
      // El botón de plegar no se mueve; el nombre y la versión salen a su lado.
      // El color ya no cambia al tocar la cabecera: va en Ajustes
      _DrawerHeader(onTap: null, toggle: toggle, expansion: expansion),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Divider(),
      ),
    ];

    // La cabecera y el pie no se mueven, tampoco en la barra de tablet:
    // siempre a la vista, y las opciones se desplazan entre los dos. En pantallas bajas (pantalla partida) dejarían sitio para dos
    // opciones: ahí se desplazan con la lista.
    return LayoutBuilder(
      builder: (context, constraints) {
        final pinEnds = constraints.maxHeight >= 560;
        return Column(
          children: [
            if (pinEnds) ...header,
            Expanded(
              child: CustomScrollView(
                // Todas las opciones montadas: la actual tiene que poder
                // traerse a la vista aunque quede lejos
                scrollCacheExtent: const ScrollCacheExtent.pixels(1000),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    sliver: SliverList.list(
                      children: [
                        if (!pinEnds) ...header,
                        // Inicio va suelto arriba: es lo primero que se ve
                        const SizedBox(height: AppSpacing.sm),
                        item(
                          '/',
                          Icons.home_outlined,
                          Icons.home,
                          context.l10n.navDashboard,
                          subtitle: context.l10n.navDashboardSubtitle,
                        ),
                        section(context.l10n.navSectionSell),
                        item(
                          '/sales',
                          Icons.point_of_sale_outlined,
                          Icons.point_of_sale,
                          context.l10n.navSales,
                          subtitle: context.l10n.navSalesSubtitle,
                        ),
                        item(
                          '/history',
                          Icons.receipt_long_outlined,
                          Icons.receipt_long,
                          context.l10n.navHistory,
                          subtitle: context.l10n.navHistorySubtitle,
                        ),
                        section(context.l10n.navSectionCatalog),
                        ValueListenableBuilder<bool>(
                          valueListenable: AppDrawer.catalogEmpty,
                          builder: (context, empty, _) {
                            // En la barra de tablet no late: el aviso de «empieza aquí» sale
                            // con el menú que se abre junto al tutorial (móvil)
                            if (!empty || inRail) {
                              return item(
                                '/inventory',
                                Icons.inventory_2_outlined,
                                Icons.inventory_2,
                                context.l10n.navInventory,
                                subtitle: context.l10n.navInventorySubtitle,
                              );
                            }
                            return _PulsingHint(
                              child: _NavItem(
                                icon: Icons.inventory_2_outlined,
                                selectedIcon: Icons.inventory_2,
                                label: context.l10n.navInventory,
                                subtitle: context.l10n.drawerStartHint,
                                selected: currentRoute == '/inventory',
                                padded: false,
                                expansion: expansion,
                                onTap: () {
                                  if (currentRoute != '/inventory') {
                                    FeedbackService.select();
                                  }
                                  go('/inventory');
                                },
                              ),
                            );
                          },
                        ),
                        item(
                          '/promotions',
                          Icons.local_offer_outlined,
                          Icons.local_offer,
                          context.l10n.navPromotions,
                          subtitle: context.l10n.navPromotionsSubtitle,
                        ),
                        item(
                          '/packs',
                          Icons.card_giftcard_outlined,
                          Icons.card_giftcard,
                          context.l10n.navPacks,
                          subtitle: context.l10n.navPacksSubtitle,
                        ),
                        section(context.l10n.navSectionData),
                        // Como sus hermanas: ruta del menú con ☰ y gesto (EXP-001)
                        item(
                          ExportScreen.routeName,
                          Icons.folder_copy_outlined,
                          Icons.folder_copy,
                          context.l10n.exportTitle,
                          subtitle: context.l10n.navExportSubtitle,
                        ),
                        item(
                          '/data-management',
                          Icons.storage_outlined,
                          Icons.storage,
                          context.l10n.navDataManagement,
                          subtitle: context.l10n.navDataManagementSubtitle,
                        ),
                        item(
                          '/changes',
                          Icons.history,
                          Icons.history,
                          context.l10n.navHistoryChanges,
                          subtitle: context.l10n.navHistoryChangesSubtitle,
                        ),
                        section(context.l10n.navSectionApp),
                        // El tutorial se abre encima de la pantalla actual (push, no replace)
                        _NavItem(
                          icon: Icons.school_outlined,
                          selectedIcon: Icons.school,
                          label: context.l10n.navTutorial,
                          subtitle: context.l10n.navTutorialSubtitle,
                          selected: false,
                          expansion: expansion,
                          onTap: () {
                            FeedbackService.select();
                            if (inRail) {
                              appNavigatorKey.currentState?.pushNamed(
                                '/tutorial',
                              );
                              return;
                            }
                            final navigator = Navigator.of(context);
                            navigator.pop();
                            navigator.pushNamed('/tutorial');
                          },
                        ),
                      ],
                    ),
                  ),
                  // El pie, solo con el menú ya desplegado del todo
                  if (!pinEnds && expansion == 1)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [_DrawerFooter()],
                      ),
                    ),
                ],
              ),
            ),
            // Plegada no hay pie; al desplegarla se abre desde abajo
            if (pinEnds)
              _Unfold(
                expansion: expansion,
                width: kRailExpandedWidth,
                child: const _DrawerFooter(),
              ),
          ],
        );
      },
    );
  }
}

/// Pie del menú, fijo abajo (en pantallas bajas, tras las opciones). En GitHub: autoría y, en fila, código, versión de
/// Google Play, incidencias de GitHub y donación. En las dos versiones: enlace a la política de
/// privacidad (Google Play exige enlazarla dentro de la app). En Play lo
/// acompaña valorar la app: es de pago (ni GitHub ni donaciones).
class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  static const _authorName = 'Néstor';

  Future<void> _open(BuildContext context, Uri url) =>
      AppDrawer.openLink(context, url);

  /// Enlace de texto del pie. Con letra grande se encoge en vez de cortarse.
  Widget _link(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String tooltip,
    required VoidCallback onPressed,
  }) => Tooltip(
    message: tooltip,
    excludeFromSemantics: true,
    child: TextButton.icon(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        textStyle: const TextStyle(fontSize: 12.5),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Semantics(
        label: tooltip,
        excludeSemantics: true,
        child: Text(label, maxLines: 1),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final privacy = _link(
      context,
      icon: Icons.privacy_tip_outlined,
      label: l10n.drawerPrivacyShort,
      tooltip: l10n.navPrivacyPolicy,
      onPressed: () => _open(context, AppDrawer.privacyUrl),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        // Constante: en Play el compilador quita autoría, GitHub y donación
        if (AppFlavor.showsCredits && !AppFlavor.isPlay)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Column(
              children: [
                // Autoría y privacidad en la misma línea
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.drawerMadeBy(_authorName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    privacy,
                  ],
                ),
                // Código, versión de Google Play, incidencias y donación
                Row(
                  children: [
                    _FooterButton(
                      icon: Icons.code,
                      label: l10n.drawerCodeShort,
                      tooltip: l10n.drawerSourceCode,
                      onPressed: () => _open(context, AppDrawer.repoUrl),
                    ),
                    const SizedBox(width: 6),
                    _FooterButton(
                      icon: Icons.shop_outlined,
                      label: l10n.drawerPlayShort,
                      tooltip: PlayPromo.playStoreLive
                          ? l10n.playPromoLiveTitle
                          : l10n.playPromoSoonTitle,
                      onPressed: () => PlayPromo.show(context),
                    ),
                    const SizedBox(width: 6),
                    _FooterButton(
                      icon: Icons.bug_report_outlined,
                      label: l10n.drawerReportShort,
                      tooltip: l10n.drawerReportProblem,
                      onPressed: () => _open(context, AppDrawer.issuesUrl),
                    ),
                    const SizedBox(width: 6),
                    _FooterButton(
                      icon: Icons.coffee_outlined,
                      label: l10n.drawerDonateShort,
                      tooltip: l10n.drawerDonate,
                      onPressed: () => _open(context, AppDrawer.donateUrl),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  privacy,
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Botón compacto del pie: icono sobre texto corto (caben cuatro), con la descripción completa
/// como tooltip.
class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Tooltip(
      message: tooltip,
      child: SizedBox(
        height: 46,
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            textStyle: const TextStyle(fontSize: 12.5),
          ),
          onPressed: onPressed,
          // Con letra grande se encoge en vez de cortarse
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(icon, size: 18), Text(label, maxLines: 1)],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Cabecera: icono de la app, nombre, versión y subtítulo.
/// 💡 Huevo de pascua: tocarla cambia el color del tema.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.onTap, this.toggle, this.expansion = 1});

  final VoidCallback? onTap;

  /// Botón de plegar la barra lateral (solo en tablet).
  final Widget? toggle;

  /// Ver [AppMenu.expansion].
  final double expansion;

  /// Etiqueta con la versión de la app.
  Widget _version(ColorScheme colors) => FutureBuilder<PackageInfo>(
    future: PackageInfo.fromPlatform(),
    builder: (context, snapshot) {
      final version = snapshot.data?.version;
      if (version == null || version.isEmpty) {
        return const SizedBox.shrink();
      }
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'v$version',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: colors.primary,
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Con letra grande el nombre se encoge en vez de cortarse
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'KeepInventory',
                  maxLines: 1,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _version(colors),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          context.l10n.drawerSubtitle,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
        ),
      ],
    );
    // Barra lateral desplegada: el botón de plegar en el mismo sitio que
    // plegada (arriba, centrado en su ancho) y los textos a su lado
    final toggle = this.toggle;
    if (toggle != null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(0, 8, 12 * expansion, 0),
        child: Row(
          children: [
            SizedBox(
              width: kRailCollapsedWidth,
              child: Center(child: toggle),
            ),
            Expanded(
              child: _Unfold(
                expansion: expansion,
                width: kRailExpandedWidth - kRailCollapsedWidth - 12,
                child: texts,
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                // El logo de la app en un solo color, sacado de su icono
                child: Image.asset(
                  'assets/icon/icon_menu.png',
                  width: 34,
                  height: 34,
                  color: colors.onPrimary,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: texts),
            ],
          ),
        ),
      ),
    );
  }
}

/// Entrada del menú: píldora redondeada; la pantalla actual va resaltada.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.padded = true,
    this.expansion = 1,
  });

  /// Ver [AppMenu.expansion]: con 0, solo el icono (con tooltip).
  final double expansion;

  /// Margen lateral propio (false si ya lo pone un envoltorio).
  final bool padded;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Mismo árbol plegado y desplegado: el icono se desliza de un sitio a otro
    // y el nombre se abre a su lado
    final pill = _NavPill(
      selected: selected,
      expansion: expansion,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12 + 4 * expansion,
          vertical: 12,
        ),
        child: Row(
          children: [
            Icon(
              selected ? selectedIcon : icon,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
            SizedBox(width: AppSpacing.lg * expansion),
            Expanded(
              child: _Unfold(
                expansion: expansion,
                // Lo que queda desplegada: márgenes, icono y hueco fuera
                width: kRailExpandedWidth - 24 - 32 - 24 - AppSpacing.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: selected ? colors.primary : colors.onSurface,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padded ? 12 : 0, vertical: 2),
      child: TooltipVisibility(
        visible: expansion == 0,
        child: Tooltip(
          message: label,
          excludeFromSemantics: expansion > 0,
          child: pill,
        ),
      ),
    );
  }
}

/// Texto del menú que se abre al desplegarlo: crece en alto y aparece, ya con
/// su ancho final ([width]) para que no cambie de renglones por el camino.
class _Unfold extends StatelessWidget {
  const _Unfold({
    required this.expansion,
    required this.width,
    required this.child,
  });

  final double expansion;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (expansion == 0) return const SizedBox.shrink();
    if (expansion == 1) return child;
    return ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        heightFactor: expansion,
        child: Opacity(
          opacity: expansion,
          child: OverflowBox(
            fit: OverflowBoxFit.deferToChild,
            alignment: Alignment.centerLeft,
            minWidth: width,
            maxWidth: width,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Píldora pulsable del menú (CORE-023): al tocar otra sección, su fondo se
/// rellena en círculo desde el punto del toque; la sección actual queda con
/// el fondo lleno, sin animaciones en reposo.
class _NavPill extends StatefulWidget {
  const _NavPill({
    required this.selected,
    required this.expansion,
    required this.onTap,
    required this.child,
  });

  final bool selected;

  /// Ver [AppMenu.expansion].
  final double expansion;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_NavPill> createState() => _NavPillState();
}

class _NavPillState extends State<_NavPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: widget.selected ? 1 : 0,
  );
  Offset? _origin;

  @override
  void initState() {
    super.initState();
    if (widget.selected) _reveal(animate: false);
  }

  /// Desplaza el menú lo justo para que la sección actual se vea entera
  /// (CORE-012); si ya se ve, no lo mueve.
  void _reveal({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        if (!mounted || Scrollable.maybeOf(context) == null) return;
        await Scrollable.ensureVisible(
          context,
          alignmentPolicy: policy,
          duration: animate && !MediaQuery.disableAnimationsOf(context)
              ? const Duration(milliseconds: 220)
              : Duration.zero,
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void didUpdateWidget(_NavPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && widget.expansion != oldWidget.expansion) {
      // La lista crece al desplegarse: la actual no se pierde de vista
      _reveal(animate: false);
    }
    if (widget.selected == oldWidget.selected) return;
    if (widget.selected) _reveal(animate: true);
    if (!widget.selected) {
      _fill.value = 0;
    } else if (!_fill.isAnimating) {
      // Seleccionada sin toque (p. ej. al volver atrás): lleno al momento
      _fill.value = 1;
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.selected && !MediaQuery.disableAnimationsOf(context)) {
      _fill.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    final color = Theme.of(context).colorScheme.primary.withValues(alpha: 0.12);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: CustomPaint(
        painter: _RevealPainter(
          progress: _fill,
          origin: () => _origin,
          color: color,
          radius: radius,
        ),
        child: InkWell(
          borderRadius: radius,
          onTapDown: (details) => _origin = details.localPosition,
          onTap: _handleTap,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Fondo de la píldora: un círculo que crece desde el toque hasta cubrirla.
class _RevealPainter extends CustomPainter {
  _RevealPainter({
    required this.progress,
    required this.origin,
    required this.color,
    required this.radius,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Offset? Function() origin;
  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutCubic.transform(progress.value);
    if (t <= 0) return;
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect);
    final paint = Paint()..color = color;
    if (t >= 1) {
      canvas.drawRRect(rrect, paint);
      return;
    }
    final center = origin() ?? rect.center;
    // Distancia a la esquina más lejana: así el círculo acaba cubriéndolo todo
    final reach = [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ].map((corner) => (corner - center).distance).reduce(math.max);
    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawCircle(center, reach * t, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_RevealPainter old) =>
      old.color != color || old.radius != radius;
}

/// Resalta una entrada con un parpadeo suave (fondo que late) para llamar
/// la atención sin molestar.
class _PulsingHint extends StatefulWidget {
  const _PulsingHint({required this.child});

  final Widget child;

  @override
  State<_PulsingHint> createState() => _PulsingHintState();
}

class _PulsingHintState extends State<_PulsingHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: colors.primary.withValues(
            alpha: 0.06 + 0.16 * _controller.value,
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: colors.primary.withValues(
              alpha: 0.3 + 0.5 * _controller.value,
            ),
          ),
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}
