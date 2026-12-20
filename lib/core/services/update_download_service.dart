import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'github_update_service.dart';

enum UpdateDownloadPhase { idle, downloading, ready, failed }

@immutable
class UpdateDownloadState {
  const UpdateDownloadState(this.phase, {this.version = '', this.progress});

  static const idle = UpdateDownloadState(UpdateDownloadPhase.idle);

  final UpdateDownloadPhase phase;
  final String version;

  /// De 0 a 1; null si Android aún no sabe el tamaño.
  final double? progress;
}

/// Descarga de la actualización en segundo plano (CORE-011, solo GitHub).
///
/// La lleva el gestor de descargas de Android, así que sigue aunque se cierre
/// la app. El instalador solo se abre cuando el usuario lo pide: si saltara
/// solo, podría cortar una venta.
class UpdateDownloadService {
  UpdateDownloadService._();

  static const _channel = MethodChannel('com.example.keepinventory/update');
  static const _idKey = 'update_download_id';
  static const _versionKey = 'update_download_version';
  static const _urlKey = 'update_download_url';

  static final ValueNotifier<UpdateDownloadState> state = ValueNotifier(
    UpdateDownloadState.idle,
  );

  /// Cada cuánto se pregunta a Android por el progreso.
  @visibleForTesting
  static Duration pollEvery = const Duration(seconds: 1);

  static Timer? _timer;
  static int? _id;
  static String? _path;
  static String _url = '';

  /// Al abrir la app: recupera la descarga a medias o terminada, y borra la de
  /// una versión que ya está instalada.
  static Future<void> restore() async {
    try {
      await _deleteOldApk();
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_idKey);
      final version = prefs.getString(_versionKey);
      if (id == null || version == null) return;
      _id = id;
      _url = prefs.getString(_urlKey) ?? '';
      final installed = (await PackageInfo.fromPlatform()).version;
      if (!GithubUpdateService.isVersionGreater(installed, version)) {
        await _clear();
        return;
      }
      await _poll(version);
    } catch (e) {
      debugPrint('No se pudo recuperar la descarga: $e');
    }
  }

  static Future<void> start({
    required String url,
    required String version,
    required String title,
  }) async {
    try {
      await _clear();
      _url = url;
      state.value = UpdateDownloadState(
        UpdateDownloadPhase.downloading,
        version: version,
      );
      final id = await _channel.invokeMethod<int>('startDownload', {
        'url': url,
        'fileName': 'update-$version.apk',
        'title': title,
      });
      _id = id;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_idKey, id!);
      await prefs.setString(_versionKey, version);
      await prefs.setString(_urlKey, url);
      _schedule(version);
    } catch (e) {
      debugPrint('No se pudo empezar la descarga: $e');
      await _fail(version);
    }
  }

  /// Tras un fallo, la misma versión otra vez.
  static Future<void> retry({required String title}) =>
      start(url: _url, version: state.value.version, title: title);

  /// Abre el instalador de Android; false si no se pudo.
  static Future<bool> install() async {
    final path = _path;
    if (path == null) return false;
    try {
      return await _channel.invokeMethod<bool>('installApk', {'path': path}) ??
          false;
    } catch (e) {
      debugPrint('No se pudo abrir el instalador: $e');
      return false;
    }
  }

  /// La versión [version] ya se está descargando o espera a instalarse: no hay
  /// que volver a ofrecerla.
  static bool handles(String version) =>
      state.value.version == version &&
      (state.value.phase == UpdateDownloadPhase.downloading ||
          state.value.phase == UpdateDownloadPhase.ready);

  static void _schedule(String version) {
    _timer?.cancel();
    _timer = Timer(pollEvery, () => _poll(version));
  }

  static Future<void> _poll(String version) async {
    final id = _id;
    if (id == null) return;
    final Map<String, Object?>? info;
    try {
      info = await _channel.invokeMapMethod<String, Object?>('downloadStatus', {
        'id': id,
      });
    } catch (e) {
      debugPrint('No se pudo consultar la descarga: $e');
      if (id == _id) await _fail(version);
      return;
    }
    // Mientras se preguntaba empezó otra
    if (id != _id) return;
    if (info == null) {
      // Cancelada por el usuario desde la notificación
      await _clear();
      return;
    }
    switch (info['state']) {
      case 'done':
        _path = info['path'] as String?;
        state.value = UpdateDownloadState(
          UpdateDownloadPhase.ready,
          version: version,
          progress: 1,
        );
      case 'failed':
        await _fail(version);
      default:
        final total = (info['total'] as num?) ?? 0;
        final downloaded = (info['downloaded'] as num?) ?? 0;
        state.value = UpdateDownloadState(
          UpdateDownloadPhase.downloading,
          version: version,
          progress: total > 0 ? (downloaded / total).clamp(0, 1) : null,
        );
        _schedule(version);
    }
  }

  static Future<void> _fail(String version) async {
    await _clear();
    state.value = UpdateDownloadState(
      UpdateDownloadPhase.failed,
      version: version,
    );
  }

  /// Olvida la descarga actual y borra su archivo.
  static Future<void> _clear() async {
    _timer?.cancel();
    final id = _id;
    _id = null;
    _path = null;
    state.value = UpdateDownloadState.idle;
    if (id == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_idKey);
    await prefs.remove(_versionKey);
    await prefs.remove(_urlKey);
    try {
      await _channel.invokeMethod<void>('removeDownload', {'id': id});
    } catch (e) {
      debugPrint('No se pudo borrar la descarga: $e');
    }
  }

  /// El APK que dejaban las versiones que descargaban dentro de la ventana.
  static Future<void> _deleteOldApk() async {
    try {
      final old = File('${(await getTemporaryDirectory()).path}/update.apk');
      if (await old.exists()) await old.delete();
    } catch (e) {
      debugPrint('No se pudo borrar el APK antiguo: $e');
    }
  }
}
