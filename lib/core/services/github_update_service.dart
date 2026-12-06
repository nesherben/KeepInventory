import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:keepinventory/l10n/generated/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class GithubUpdateService {
  static const _installer = MethodChannel('com.example.keepinventory/update');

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
  @visibleForTesting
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

  static Future<bool> downloadAndInstall(
    String apkUrl,
    Function(double) onProgress,
  ) async {
    File? file;
    IOSink? sink;
    // Fuera del try para cerrarlo también si la descarga falla a medias
    final client = http.Client();

    try {
      debugPrint('Iniciando descarga desde: $apkUrl');
      final request = http.Request('GET', Uri.parse(apkUrl));
      final response = await client.send(request);

      if (response.statusCode != 200) {
        debugPrint('Error del servidor: Código ${response.statusCode}');
        return false;
      }

      final contentLength = response.contentLength ?? 0;
      int downloaded = 0;

      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/update.apk';
      file = File(filePath);

      if (await file.exists()) {
        await file.delete();
      }

      sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        downloaded += chunk.length;
        if (contentLength > 0) {
          onProgress(downloaded / contentLength);
        } else {
          onProgress(0.5);
        }
      }

      await sink.flush();
      await sink.close();

      debugPrint('Descarga completada al 100%. Guardando archivo...');
      debugPrint('Abriendo instalador en: $filePath');

      // Abre el instalador de Android (UpdateInstaller.kt, solo en GitHub)
      final opened = await _installer.invokeMethod<bool>('installApk', {
        'path': filePath,
      });
      return opened ?? false;
    } catch (e) {
      debugPrint('Excepción crítica al iniciar descarga: $e');

      await sink?.close();
      if (file != null && await file.exists()) {
        await file.delete();
      }

      return false;
    } finally {
      client.close();
    }
  }
}
