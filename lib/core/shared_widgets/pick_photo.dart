import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../services/image_compression_service.dart';
import 'app_alerts.dart';

final ImagePicker _picker = ImagePicker();

/// Toma una foto con la cámara o la elige de la galería y la devuelve ya
/// comprimida. Null si el usuario cancela o algo falla; si falta el permiso
/// (cámara o fotos denegados) o la foto no se puede leer, se avisa en vez de
/// dejar escapar el error.
Future<Uint8List?> pickCompressedPhoto(
  BuildContext context,
  ImageSource source,
) async {
  try {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return null;
    return await ImageCompressionService.compressFile(File(picked.path));
  } on PlatformException catch (e) {
    debugPrint('No se pudo elegir la foto: $e');
    if (context.mounted) {
      final denied = e.code.contains('access_denied');
      AppAlerts.showWarning(
        context,
        denied ? context.l10n.photoAccessDenied : context.l10n.photoPickFailed,
      );
    }
  } catch (e) {
    debugPrint('No se pudo cargar la foto: $e');
    if (context.mounted) {
      AppAlerts.showWarning(context, context.l10n.photoPickFailed);
    }
  }
  return null;
}
