import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../features/sales/presentation/cart_session.dart';
import 'app_dialogs.dart';

/// Atrás en una sección (CORE-025): cierra lo abierto encima, vuelve a la
/// pantalla de debajo o a Inicio y, en Inicio, pide confirmación para salir.
///
/// Solo puede haber uno por ruta: una pantalla con algo propio que cerrar lo
/// pasa en [onBack] en vez de añadir otro `PopScope`.
class AppBackScope extends StatelessWidget {
  const AppBackScope({
    super.key,
    required this.child,
    this.isHome = false,
    this.onBack,
  });

  final Widget child;
  final bool isHome;

  /// Devuelve true si la pantalla ya ha atendido el Atrás.
  final bool Function()? onBack;

  Future<void> _handleBack(BuildContext context) async {
    final navigator = Navigator.of(context);
    // Menú lateral abierto: se cierra primero (el PopScope lo habría saltado)
    if (ModalRoute.of(context)?.willHandlePopInternally ?? false) {
      navigator.pop();
      return;
    }
    if (onBack?.call() ?? false) return;
    if (navigator.canPop()) {
      navigator.pop();
    } else if (!isHome) {
      navigator.pushNamedAndRemoveUntil('/', (_) => false);
    } else if (await _confirmExit(context)) {
      await SystemNavigator.pop();
    }
  }

  Future<bool> _confirmExit(BuildContext context) async {
    // El carrito solo vive en memoria: cerrar la app lo pierde
    final hasCart = !CartSession.instance.isEmpty;
    final exit = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          hasCart
              ? dialogContext.l10n.salesLeaveCartTitle
              : dialogContext.l10n.appExitTitle,
        ),
        content: Text(
          hasCart
              ? dialogContext.l10n.salesLeaveCartBody
              : dialogContext.l10n.appExitBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.salesLeaveCartStay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.salesLeaveCartExit),
          ),
        ],
      ),
    );
    return exit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack(context);
      },
      child: child,
    );
  }
}
