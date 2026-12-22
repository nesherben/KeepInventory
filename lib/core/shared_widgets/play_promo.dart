import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../config/app_flavor.dart';
import '../services/app_preferences.dart';
import 'app_drawer.dart';
import 'app_ui.dart';
import 'coach_marks.dart';

import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

/// Aviso de la versión de Google Play, solo en la versión de GitHub: sale al
/// abrir la app (cuando ya esté publicada) y desde el botón "Play" del menú.
abstract final class PlayPromo {
  /// false hasta que la app esté publicada en Google Play: el aviso no sale
  /// al arrancar y, desde el menú, dice "Próximamente" y no enlaza. Ponerlo a true en la release de ese día.
  static const bool playStoreLive = false;

  static final playStoreUrl = Uri.parse(
    'https://play.google.com/store/apps/details?id=io.github.nesherben.keepinventory',
  );

  static bool _launchChecked = false;

  /// Solo al arrancar la app: el primer intento consume el aviso aunque no se
  /// muestre (tutorial pendiente, otra pantalla encima…), así nunca sale al
  /// volver más tarde a Inicio.
  static Future<void> showOnLaunch(BuildContext context) async {
    if (!AppFlavor.showsCredits || !playStoreLive || _launchChecked) return;
    _launchChecked = true;
    if (!AppPreferences.tutorialSeen ||
        !AppPreferences.isCoachSeen('dashboard')) {
      return;
    }
    // Tampoco encima de una guía de pantalla (es una capa, no una ruta)
    if (ModalRoute.of(context)?.isCurrent == false || CoachMarks.isShowing) {
      return;
    }
    await show(context);
  }

  static Future<void> show(BuildContext context) {
    if (!AppFlavor.showsCredits) return Future.value();
    return showAppDialog<void>(
      context: context,
      builder: (_) => const _PlayPromoDialog(),
    );
  }
}

class _PlayPromoDialog extends StatelessWidget {
  const _PlayPromoDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    const live = PlayPromo.playStoreLive;

    Widget perk(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          IconBadge(icon, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );

    return AlertDialog(
      // En horizontal no cabe entero: se desplaza en vez de cortarse
      scrollable: true,
      icon: Icon(Icons.shop_outlined, color: colors.primary, size: 32),
      title: Text(live ? l10n.playPromoLiveTitle : l10n.playPromoSoonTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.playPromoIntro),
          const SizedBox(height: 8),
          perk(Icons.cloud_outlined, l10n.playPromoDrive),
          perk(Icons.system_update_outlined, l10n.playPromoUpdates),
          perk(Icons.folder_off_outlined, l10n.playPromoNoFiles),
          SectionLabel(
            l10n.playPromoMoreTitle,
            padding: const EdgeInsets.only(top: 12, bottom: 4),
          ),
          perk(Icons.picture_as_pdf_outlined, l10n.playPromoReport),
          perk(Icons.palette_outlined, l10n.playPromoColors),
          perk(Icons.volume_up_outlined, l10n.playPromoSounds),
          perk(Icons.payments_outlined, l10n.playPromoPayments),
          perk(Icons.bug_report_outlined, l10n.playPromoReportProblem),
          perk(Icons.favorite_outline, l10n.playPromoSupport),
          if (!live) ...[
            const SizedBox(height: 8),
            Text(
              l10n.playPromoSoonFooter,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ],
      ),
      actions: live
          ? [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.playPromoLater),
              ),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  AppDrawer.openLink(context, PlayPromo.playStoreUrl);
                },
                icon: const Icon(Icons.shop_outlined, size: 18),
                label: Text(l10n.playPromoOpen),
              ),
            ]
          : [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.playPromoGotIt),
              ),
            ],
    );
  }
}
