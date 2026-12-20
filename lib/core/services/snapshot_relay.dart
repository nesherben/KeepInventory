import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

/// Puente entre la tarea de las 00:00 y la app abierta (BKP-001).
///
/// Corren en isolates distintos del mismo proceso y comparten el único hilo de
/// sqflite: si la tarea bloqueara la BD con su propia conexión, una lectura de
/// la app la dejaría colgada. Por eso le pide a la app que copie ella, con la
/// conexión que ya tiene abierta.
class SnapshotRelay {
  SnapshotRelay._();

  static const _portName = 'keepinventory.snapshot';
  static ReceivePort? _port;

  /// La app atiende las peticiones de la tarea; llamarlo más veces no hace nada.
  static void serve(Future<void> Function(String destPath) snapshot) {
    if (_port != null) return;
    final port = _port = ReceivePort();
    // Puede quedar el nombre de una app ya cerrada en el mismo proceso
    IsolateNameServer.removePortNameMapping(_portName);
    IsolateNameServer.registerPortWithName(port.sendPort, _portName);
    port.listen((message) async {
      final [String destPath, SendPort reply] = message as List;
      // Primero «te oigo»: la copia puede tardar
      reply.send(null);
      try {
        await snapshot(destPath);
        reply.send(true);
      } catch (e) {
        reply.send('$e');
      }
    });
  }

  /// Para tests.
  static void stop() {
    _port?.close();
    _port = null;
    IsolateNameServer.removePortNameMapping(_portName);
  }

  /// Pide la copia a la app. Devuelve false si no hay app que la haga (o es
  /// este mismo isolate) y lanza si la app lo intentó y falló.
  static Future<bool> request(
    String destPath, {
    Duration answerTimeout = const Duration(seconds: 3),
    Duration copyTimeout = const Duration(minutes: 1),
  }) async {
    if (_port != null) return false;
    final app = IsolateNameServer.lookupPortByName(_portName);
    if (app == null) return false;
    final port = ReceivePort();
    final answers = StreamIterator<Object?>(port);
    try {
      // Lista y no Record: entre motores de Flutter distintos (app y tarea)
      // solo se pueden enviar tipos básicos
      app.send([destPath, port.sendPort]);
      // Nombre de una app ya cerrada: no contesta nadie
      final heard = await answers.moveNext().timeout(
        answerTimeout,
        onTimeout: () => false,
      );
      if (!heard) return false;
      await answers.moveNext().timeout(copyTimeout);
      final result = answers.current;
      if (result != true) throw StateError('Copia fallida en la app: $result');
      return true;
    } finally {
      port.close();
    }
  }
}
