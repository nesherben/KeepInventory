import 'dart:isolate';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/snapshot_relay.dart';

/// Pide la copia desde otro isolate, como la tarea de las 00:00.
Future<Object> _askFromTask(String path) => Isolate.run(() async {
  try {
    return await SnapshotRelay.request(
      path,
      answerTimeout: const Duration(milliseconds: 500),
    );
  } catch (e) {
    return '$e';
  }
});

void main() {
  tearDown(SnapshotRelay.stop);

  test('con la app abierta, la copia la hace la app', () async {
    final asked = <String>[];
    SnapshotRelay.serve((path) async => asked.add(path));
    expect(await _askFromTask('copia.db'), isTrue);
    expect(asked, ['copia.db']);
  });

  test('sin app abierta, la tarea copia por su cuenta', () async {
    expect(await _askFromTask('copia.db'), isFalse);
  });

  test('una app ya cerrada no contesta: no se queda esperando', () async {
    final dead = ReceivePort();
    IsolateNameServer.registerPortWithName(
      dead.sendPort,
      'keepinventory.snapshot',
    );
    dead.close();
    expect(await _askFromTask('copia.db'), isFalse);
  });

  test('si la app falla al copiar, la tarea lo sabe', () async {
    SnapshotRelay.serve((_) async => throw StateError('disco lleno'));
    expect(await _askFromTask('copia.db'), contains('disco lleno'));
  });

  test('la app no se pide la copia a sí misma', () async {
    SnapshotRelay.serve((_) async => fail('no debe llegar'));
    expect(await SnapshotRelay.request('copia.db'), isFalse);
  });
}
