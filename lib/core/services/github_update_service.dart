import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Busca versiones nuevas en GitHub Releases y compara números de versión.
class GithubUpdateService {
  // 💡 CAMBIO 1: Quitamos '/latest' del final para obtener la lista completa de releases
  static const String _repoUrl =
      'https://api.github.com/repos/nesherben/KeepInventory/releases';

  /// Con [throwOnError] (búsqueda manual) los fallos de red o de GitHub se
  /// relanzan para avisar de error en vez de decir "ya está al día".
  static Future<Map<String, dynamic>?> checkForUpdate(
    AppLocalizations l10n, {
    bool throwOnError = false,
  }) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final localVersion = packageInfo.version;

      final response = await http
          .get(
            Uri.parse(_repoUrl),
            headers: {'User-Agent': 'KeepInventory-App'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // 💡 CAMBIO 2: Ahora recibimos una LISTA de releases
        final List<dynamic> releases = json.decode(response.body);

        // Filtramos para ignorar versiones "draft" o "pre-releases" si las hubiera
        final validReleases = releases
            .where((r) => r['draft'] == false && r['prerelease'] == false)
            .toList();

        if (validReleases.isEmpty) return null;

        // La versión más reciente siempre es la primera de la lista
        final latestRelease = validReleases.first;
        String latestTag = latestRelease['tag_name']
            .replaceAll(RegExp(r'[vV]'), '')
            .trim();

        // 💡 CAMBIO 3: Si la más reciente es mayor que la nuestra, recopilamos el historial
        if (isVersionGreater(localVersion, latestTag)) {
          // Buscamos el link directo al APK
          String downloadUrl = latestRelease['html_url'];
          if (latestRelease['assets'] != null &&
              latestRelease['assets'].isNotEmpty) {
            downloadUrl = latestRelease['assets'][0]['browser_download_url'];
          }

          // Construimos el CHANGELOG ACUMULATIVO
          StringBuffer cumulativeNotes = StringBuffer();

          for (var release in validReleases) {
            String currentLoopTag = release['tag_name']
                .replaceAll(RegExp(r'[vV]'), '')
                .trim();

            // Si esta versión de la iteración es MAYOR que la que tenemos instalada, sumamos sus notas
            if (isVersionGreater(localVersion, currentLoopTag)) {
              cumulativeNotes.writeln(
                l10n.updateReleaseHeading(currentLoopTag),
              );
              cumulativeNotes.writeln(
                release['body']?.trim() ?? l10n.updateGenericReleaseNotes,
              );
              cumulativeNotes.writeln(
                '\n---------------------------\n',
              ); // Separador visual
            } else {
              // Si llegamos a la versión actual (o una más vieja), cortamos el bucle.
              break;
            }
          }

          return {
            'version': latestTag,
            'notes': cumulativeNotes.toString().trim(),
            'url': downloadUrl,
          };
        }
      } else if (throwOnError) {
        throw http.ClientException('GitHub ${response.statusCode}');
      }
      return null;
    } catch (e) {
      debugPrint('Error comprobando actualizaciones: $e');
      if (throwOnError) rethrow;
      return null;
    }
  }

  /// true si [remote] es más nueva que [local], comparando número a número
  /// ("2.0.2.1" > "2.0.2": así funcionan las releases hotfix de GitHub).
  static bool isVersionGreater(String local, String remote) {
    List<int> localParts = local
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    List<int> remoteParts = remote
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();

    final maxLength = localParts.length > remoteParts.length
        ? localParts.length
        : remoteParts.length;

    for (int i = 0; i < maxLength; i++) {
      int l = i < localParts.length ? localParts[i] : 0;
      int r = i < remoteParts.length ? remoteParts[i] : 0;
      if (r > l) return true;
      if (r < l) return false;
    }
    return false;
  }
}
