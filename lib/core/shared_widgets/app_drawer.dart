import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 💡 NUEVO
import 'package:url_launcher/url_launcher.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../config/app_flavor.dart';
import 'app_alerts.dart';
import 'app_side_rail.dart';
import 'app_ui.dart';
import 'play_promo.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  // Lista de colores del huevo de pascua (guardamos un identificador único en 'key')
  static final List<Map<String, dynamic>> _themeColors = [
    {'color': null, 'key': 'default'},
    {'color': Colors.blue, 'key': 'blue'},
    {'color': Colors.teal, 'key': 'teal'},
    {'color': Colors.deepPurple, 'key': 'purple'},
    {'color': Colors.redAccent, 'key': 'red'},
    {'color': Colors.orangeAccent, 'key': 'orange'},
  ];

  /// true mientras el inventario está vacío: la entrada Inventario parpadea
  /// con "¡Empieza añadiendo productos!". Lo actualizan Inicio e Inventario.
  static final ValueNotifier<bool> catalogEmpty = ValueNotifier(false);

  static final donateUrl = Uri.parse('https://www.paypal.me/nestor8299');
  static final repoUrl = Uri.parse(
    'https://github.com/nesherben/KeepInventory',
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
  static int _currentColorIndex = 0;

  // 💡 NUEVO: Método para cargar el tema guardado al iniciar la app
  static Future<void> loadSavedTheme() async {
    // En GitHub el color es fijo: se ignora lo guardado (no se borra)
    if (!AppFlavor.hasThemeColors) return;
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString('selected_theme_key') ?? 'default';

    // Buscamos qué índice corresponde a la clave guardada
    final index = _themeColors.indexWhere((item) => item['key'] == savedKey);
    if (index != -1) {
      _currentColorIndex = index;
      customThemeNotifier.value =
          _themeColors[_currentColorIndex]['color'] as Color?;
    }
  }

  static void cycleTheme(BuildContext context) async {
    if (!AppFlavor.hasThemeColors) return;
    _currentColorIndex = (_currentColorIndex + 1) % _themeColors.length;
    final selectedTheme = _themeColors[_currentColorIndex];

    // Cambiamos el color en caliente
    customThemeNotifier.value = selectedTheme['color'] as Color?;
    final themeLabel = _themeName(context, selectedTheme['key']);
    final message = context.l10n.themeChanged(themeLabel);

    // Guardamos la preferencia en el dispositivo de forma permanente
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_theme_key', selectedTheme['key']);
    if (!context.mounted) return;

    AppAlerts.showSuccess(
      context,
      message,
      duration: const Duration(seconds: 2),
    );
  }

  static String _themeName(BuildContext context, String key) => switch (key) {
    'blue' => context.l10n.themeNameBlue,
    'teal' => context.l10n.themeNameGreen,
    'purple' => context.l10n.themeNamePurple,
    'red' => context.l10n.themeNameRed,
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
    this.collapsed = false,
    this.toggle,
  });

  /// Dentro de la barra lateral (navega con el navegador global, sin cerrar
  /// ningún menú).
  final bool inRail;

  /// Solo iconos (con tooltip) y separadores en lugar de títulos de sección.
  final bool collapsed;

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
      String? subtitle,
    }) => _NavItem(
      icon: icon,
      selectedIcon: selectedIcon,
      label: label,
      subtitle: subtitle,
      selected: currentRoute == route,
      collapsed: collapsed,
      onTap: () => go(route),
    );

    Widget section(String text) => collapsed
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Divider(height: 1),
          )
        : SectionLabel(text, padding: const EdgeInsets.fromLTRB(28, 20, 16, 8));

    // En pantallas bajas (móvil en horizontal) el pie fijo dejaría sitio
    // para dos opciones: ahí va al final de la lista y se desplaza con ella.
    return LayoutBuilder(
      builder: (context, constraints) {
        final pinFooter = constraints.maxHeight >= 560;
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                children: [
                  if (collapsed) ...[
                    if (toggle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Center(child: toggle),
                      ),
                  ] else
                    _DrawerHeader(
                      onTap: AppFlavor.hasThemeColors
                          ? () => AppDrawer.cycleTheme(context)
                          : null,
                      trailing: toggle,
                    ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Divider(),
                  ),
                  // Inicio va suelto arriba: es lo primero que se ve
                  const SizedBox(height: AppSpacing.sm),
                  item(
                    '/',
                    Icons.home_outlined,
                    Icons.home,
                    context.l10n.navDashboard,
                  ),
                  section(context.l10n.navSectionSell),
                  item(
                    '/sales',
                    Icons.point_of_sale_outlined,
                    Icons.point_of_sale,
                    context.l10n.navSales,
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
                          collapsed: collapsed,
                          onTap: () => go('/inventory'),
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
                  ),
                  section(context.l10n.navSectionData),
                  item(
                    '/changes',
                    Icons.history,
                    Icons.history,
                    context.l10n.navHistoryChanges,
                    subtitle: context.l10n.navHistoryChangesSubtitle,
                  ),
                  item(
                    '/data-management',
                    Icons.storage_outlined,
                    Icons.storage,
                    context.l10n.navDataManagement,
                  ),
                  section(context.l10n.navSectionHelp),
                  // El tutorial se abre encima de la pantalla actual (push, no replace)
                  _NavItem(
                    icon: Icons.school_outlined,
                    selectedIcon: Icons.school,
                    label: context.l10n.navTutorial,
                    subtitle: context.l10n.navTutorialSubtitle,
                    selected: false,
                    collapsed: collapsed,
                    onTap: () {
                      if (inRail) {
                        appNavigatorKey.currentState?.pushNamed('/tutorial');
                        return;
                      }
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      navigator.pushNamed('/tutorial');
                    },
                  ),
                  if (!collapsed && !pinFooter) const _DrawerFooter(),
                ],
              ),
            ),
            // Plegada no hay pie: solo en el menú desplegado.
            if (!collapsed && pinFooter) const _DrawerFooter(),
          ],
        );
      },
    );
  }
}

/// Pie fijo del menú. En GitHub: autoría y, en fila, código, versión de
/// Google Play y donación. En las dos versiones: enlace a la política de
/// privacidad (Google Play exige enlazarla dentro de la app). En Play solo
/// queda ese enlace: la app es de pago (ni GitHub ni donaciones).
class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  static const _authorName = 'Néstor';

  Future<void> _open(BuildContext context, Uri url) =>
      AppDrawer.openLink(context, url);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Constante: en Play el compilador quita autoría, GitHub y donación
              if (AppFlavor.showsCredits) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    context.l10n.drawerMadeBy(_authorName),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Código, versión de Google Play y donación, en fila
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    children: [
                      _FooterButton(
                        icon: Icons.code,
                        label: context.l10n.drawerCodeShort,
                        tooltip: context.l10n.drawerSourceCode,
                        onPressed: () => _open(context, AppDrawer.repoUrl),
                      ),
                      const SizedBox(width: 6),
                      _FooterButton(
                        icon: Icons.shop_outlined,
                        label: context.l10n.drawerPlayShort,
                        tooltip: PlayPromo.playStoreLive
                            ? context.l10n.playPromoLiveTitle
                            : context.l10n.playPromoSoonTitle,
                        onPressed: () => PlayPromo.show(context),
                      ),
                      const SizedBox(width: 6),
                      _FooterButton(
                        icon: Icons.coffee_outlined,
                        label: context.l10n.drawerDonateShort,
                        tooltip: context.l10n.drawerDonate,
                        onPressed: () => _open(context, AppDrawer.donateUrl),
                      ),
                    ],
                  ),
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                  onPressed: () => _open(context, AppDrawer.privacyUrl),
                  icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                  label: Text(context.l10n.navPrivacyPolicy),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Botón compacto del pie: icono y texto corto, con la descripción completa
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
        height: 42,
        child: FilledButton.tonalIcon(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            textStyle: const TextStyle(fontSize: 13),
          ),
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(label, maxLines: 1, overflow: TextOverflow.fade),
        ),
      ),
    ),
  );
}

/// Cabecera: icono de la app, nombre, versión y subtítulo.
/// 💡 Huevo de pascua: tocarla cambia el color del tema.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.onTap, this.trailing});

  final VoidCallback? onTap;

  /// Botón de plegar la barra lateral (solo en tablet).
  final Widget? trailing;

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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.storefront,
                  color: colors.onPrimary,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Flexible(
                          child: Text(
                            'KeepInventory',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        // Con el botón de plegar (barra) la versión va en el subtítulo
                        if (trailing == null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          _version(colors),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            context.l10n.drawerSubtitle,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (trailing != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          _version(colors),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              ?trailing,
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
    this.collapsed = false,
  });

  /// Solo el icono (con tooltip), para la barra plegada.
  final bool collapsed;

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
    if (collapsed) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: padded ? 12 : 0, vertical: 2),
        child: Tooltip(
          message: label,
          child: Material(
            color: selected
                ? colors.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: onTap,
              child: SizedBox(
                height: 48,
                child: Center(
                  child: Icon(
                    selected ? selectedIcon : icon,
                    color: selected ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padded ? 12 : 0, vertical: 2),
      child: Material(
        color: selected
            ? colors.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  selected ? selectedIcon : icon,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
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
