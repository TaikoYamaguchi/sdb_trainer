import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const storage = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false, migrateOnAlgorithmChange: false));
const expectedEmail = 'prior7@example.invalid';
const expectedToken = 'synthetic-session-7';

Future<Map> session(String operation, [Map<String, Object> arguments = const {}]) async {
  print('U2_LAB_OPERATION $operation');
  final result = await channel.invokeMapMethod(operation, arguments);
  if (result == null) throw StateError('Missing native session result');
  return result;
}

void expect(bool ok, String detail) {
  if (!ok) throw StateError(detail);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final client = HttpClient();
    final response = await (await client.getUrl(Uri.parse('http://127.0.0.1:19127/lab'))).close();
    final control = jsonDecode(await response.transform(utf8.decoder).join());
    client.close();
    expect(control['isolation'] == 'u2-api30-loopback', 'Unexpected receiver');
    final mode = control['mode'];
    final previous = await session('sessionSnapshot');
    print('U2_LAB_OPERATION read-sentinels');
    expect(await storage.read(key: 'sdb_theme') == 'dark', 'Theme changed');
    expect(await storage.read(key: 'sdb_fontSize') == '0.9', 'Font size changed');
    expect(await storage.read(key: 'sdb_HomeExList') == '["바벨 스쿼트","바벨 데드리프트","바벨 벤치 프레스"]', 'Exercise list changed');
    if (mode == 'candidate-import') {
      expect(previous['state'] == 'legacy' && previous['generation'] == 0, 'Expected prior cohort');
      expect(previous['email'] == expectedEmail && previous['token'] == expectedToken, 'Prior pair changed');
      expect(await storage.read(key: 'sdb_token') == null, 'Unverified account is visible');
      final result = await session('activateSession', {'generation': 0, 'email': expectedEmail, 'token': expectedToken});
      expect(result['state'] == 'active' && result['generation'] == 1, 'Incomplete import');
    } else if (mode == 'candidate-revoke') {
      expect(previous['state'] == 'active' && previous['generation'] == 1, 'Import did not survive restart');
      expect(await storage.read(key: 'sdb_token') == expectedToken, 'Active token changed');
      final revoked = await session('revokeSession', {'generation': 1});
      expect(revoked['state'] == 'revoked' && revoked['generation'] == 2, 'Unconfirmed logout');
      try {
        await session('activateSession', {'generation': 1, 'email': expectedEmail, 'token': expectedToken});
        throw StateError('Obsolete exchange was accepted');
      } on PlatformException catch (error) {
        expect(error.code == 'storage_unavailable', 'Unexpected rejection');
      }
    } else if (mode == 'candidate-cold') {
      expect(previous['state'] == 'revoked' && previous['generation'] == 2, 'Revocation was lost');
      expect(await storage.read(key: 'sdb_email') == null && await storage.read(key: 'sdb_token') == null,
          'Revoked pair remains visible');
    } else {
      throw StateError('Unknown fixture operation');
    }
    print('U2_LAB_STORAGE_PASS $mode');
    runApp(const MaterialApp(home: Text('Synthetic storage check passed')));
  } catch (failure) {
    print('U2_LAB_STORAGE_FAILED ${failure.runtimeType} $failure');
    runApp(const MaterialApp(home: Text('Synthetic storage check failed')));
  }
}
