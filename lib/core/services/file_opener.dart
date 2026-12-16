import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Abre un archivo con otra app de Android (visor de PDF, hoja de cálculo…).
class FileOpener {
  static const _channel = MethodChannel('com.example.keepinventory/database');

  /// Devuelve false si no hay ninguna app que lo abra.
  static Future<bool> open(String path, String mime) async {
    try {
      return await _channel.invokeMethod<bool>('openFile', {
            'path': path,
            'mime': mime,
          }) ??
          false;
    } catch (e) {
      debugPrint('No se pudo abrir $path: $e');
      return false;
    }
  }
}
