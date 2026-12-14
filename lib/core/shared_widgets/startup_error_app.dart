import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_locale_resolution.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

import '../theme/app_theme.dart';
import 'app_text_scale.dart';
import 'app_ui.dart';
import 'system_bars.dart';

/// App mínima para cuando falla el arranque (CORE-034): sin rutas ni menú,
/// porque nada de lo que hay detrás funciona sin la base de datos.
class StartupErrorApp extends StatefulWidget {
  const StartupErrorApp({super.key, required this.onRetry});

  /// Repite el arranque. Si va bien, sustituye esta app por la normal.
  final Future<void> Function() onRetry;

  @override
  State<StartupErrorApp> createState() => _StartupErrorAppState();
}

class _StartupErrorAppState extends State<StartupErrorApp> {
  bool _retrying = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    await widget.onRetry();
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    localeListResolutionCallback: resolveAppLocaleList,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    builder: (context, child) => SystemBars(child: AppTextScale(child: child!)),
    home: Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: _retrying
              ? const Center(child: CircularProgressIndicator())
              : EmptyState(
                  icon: Icons.sync_problem,
                  title: context.l10n.startupErrorTitle,
                  message: context.l10n.startupErrorMessage,
                  action: FilledButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.l10n.retry),
                  ),
                ),
        ),
      ),
    ),
  );
}
