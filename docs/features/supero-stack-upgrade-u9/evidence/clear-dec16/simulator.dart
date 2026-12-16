import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';

const _marker = '_supero_account_v1';
const _revoked = '{"generation":2,"state":"revoked"}';
const _seed = {
  'sdb_email': 'fixture@example.invalid',
  'sdb_token': 'generated',
  'sdb_theme': 'dark',
  'sdb_HomeExList': '["generated"]',
  _marker: _revoked,
};

void _require(bool ok) {
  if (!ok) throw StateError('Unexpected simulator state');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final env = Platform.environment;
  final device = env['SIMULATOR_UDID'];
  final phase = env['SUPERO_PHASE'];
  if (!Platform.isIOS ||
      device == null ||
      device.isEmpty ||
      env['SUPERO_OWNED'] != device ||
      !{'seed', 'recover'}.contains(phase)) {
    return;
  }
  final receipt = File('${Directory.systemTemp.path}/supero-$phase');
  try {
    if (phase == 'seed') {
      for (final key in _seed.keys) {
        _require(await appStorage.read(key: key) == null);
      }
      for (final entry in _seed.entries) {
        await appStorage.write(key: entry.key, value: entry.value);
      }
    }
    for (final entry in _seed.entries) {
      _require(await appStorage.read(key: entry.key) == entry.value);
    }
    if (phase == 'recover') {
      final sessions = AccountSessions.platform;
      final restored = await sessions.restore<String>((_, _) async {
        throw StateError('Unexpected verification');
      });
      _require(restored == null);
      _require(await appStorage.read(key: _marker) == _revoked);
      _require(await appStorage.read(key: 'sdb_email') == null);
      _require(await appStorage.read(key: 'sdb_token') == null);
      final attempt = await sessions.begin();
      _require(attempt.generation == 2);
      final active = await sessions.activate(
        attempt,
        'new@example.invalid',
        'fresh',
      );
      sessions.acknowledge(attempt);
      _require(active.generation == 3 && await sessions.active() == active);
      await sessions.revoke(expected: active.generation);
      _require(await appStorage.read(key: 'sdb_email') == null);
      _require(await appStorage.read(key: 'sdb_token') == null);
      _require(
        await appStorage.read(key: _marker) ==
            '{"generation":4,"state":"revoked"}',
      );
      for (final key in ['sdb_theme', 'sdb_HomeExList']) {
        _require(await appStorage.read(key: key) == _seed[key]);
      }
    }
    await receipt.writeAsString('ok', flush: true);
  } catch (_) {
    await receipt.writeAsString('failed', flush: true);
  }
}
