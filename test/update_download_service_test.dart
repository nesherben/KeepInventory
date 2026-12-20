import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/update_download_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const channel = MethodChannel('com.example.keepinventory/update');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  late List<MethodCall> calls;
  late Map<String, Object?>? status;

  UpdateDownloadState state() => UpdateDownloadService.state.value;
  List<String> names() => [for (final c in calls) c.method];
  Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 40));

  Future<void> start([String version = '2.8.0']) => UpdateDownloadService.start(
    url: 'https://example.invalid/app.apk',
    version: version,
    title: 'KeepInventory',
  );

  setUp(() {
    calls = [];
    status = {'state': 'running', 'downloaded': 25, 'total': 100};
    UpdateDownloadService.pollEvery = const Duration(milliseconds: 5);
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'KeepInventory',
      packageName: 'test',
      version: '2.7.2',
      buildNumber: '1',
      buildSignature: '',
    );
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'startDownload' => 7,
        'downloadStatus' => status,
        'installApk' => true,
        _ => null,
      };
    });
  });

  tearDown(() async {
    // Cancelada: vuelve al estado inicial y para las consultas
    status = null;
    await tick();
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('progreso, lista y sin abrir el instalador sola', () async {
    await start();
    await tick();
    expect(state().phase, UpdateDownloadPhase.downloading);
    expect(state().progress, 0.25);
    expect(UpdateDownloadService.handles('2.8.0'), isTrue);
    expect(UpdateDownloadService.handles('2.9.0'), isFalse);

    status = {'state': 'done', 'path': '/x/update.apk'};
    await tick();
    expect(state().phase, UpdateDownloadPhase.ready);
    expect(names(), isNot(contains('installApk')));

    expect(await UpdateDownloadService.install(), isTrue);
    expect(calls.last.arguments, {'path': '/x/update.apk'});
  });

  test('un fallo se puede reintentar con la misma versión', () async {
    await start();
    status = {'state': 'failed'};
    await tick();
    expect(state().phase, UpdateDownloadPhase.failed);
    expect(names(), contains('removeDownload'));

    status = {'state': 'running', 'downloaded': 0, 'total': -1};
    await UpdateDownloadService.retry(title: 'KeepInventory');
    await tick();
    expect(state().phase, UpdateDownloadPhase.downloading);
    expect(state().version, '2.8.0');
    expect(state().progress, isNull);
    final started = calls.lastWhere((c) => c.method == 'startDownload');
    expect((started.arguments as Map)['url'], contains('app.apk'));
  });

  test('cancelada desde la notificación: sin aviso de error', () async {
    await start();
    status = null;
    await tick();
    expect(state().phase, UpdateDownloadPhase.idle);
  });

  test('al abrir recupera la descarga terminada', () async {
    SharedPreferences.setMockInitialValues({
      'update_download_id': 7,
      'update_download_version': '2.8.0',
      'update_download_url': 'https://example.invalid/app.apk',
    });
    status = {'state': 'done', 'path': '/x/update.apk'};
    await UpdateDownloadService.restore();
    expect(state().phase, UpdateDownloadPhase.ready);
    expect(names(), isNot(contains('startDownload')));
    // Se deja limpio para el siguiente test
    PackageInfo.setMockInitialValues(
      appName: 'KeepInventory',
      packageName: 'test',
      version: '2.8.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await UpdateDownloadService.restore();
  });

  test('al abrir ya actualizada borra el APK', () async {
    SharedPreferences.setMockInitialValues({
      'update_download_id': 7,
      'update_download_version': '2.7.2',
    });
    await UpdateDownloadService.restore();
    expect(state().phase, UpdateDownloadPhase.idle);
    expect(names(), ['removeDownload']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('update_download_id'), isNull);
  });
}
