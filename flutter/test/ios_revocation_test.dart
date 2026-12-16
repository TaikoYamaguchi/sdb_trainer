import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _record = '_supero_account_v1';
const _email = 'sdb_email';
const _token = 'sdb_token';
const _settings = {
  'sdb_theme': 'dark',
  'sdb_HomeExList': '["fixture"]',
  'sdb_isStart': 'true',
  'sdb_initialRindex': '3',
};
const _pair = {_email: 'fixture@example.invalid', _token: 'generated'};
const _revoked = '{"generation":2,"state":"revoked"}';

class _Keychain {
  final data = {..._settings, ..._pair};
  final deletes = <String>[];
  FutureOr<void> Function(String, String)? before;
  String? ignored;
  bool loseReply = false;

  Future<Object?> handle(MethodCall call) async {
    final key = call.arguments['key'] as String;
    await before?.call(call.method, key);
    switch (call.method) {
      case 'read':
        return data[key];
      case 'write':
        if (ignored != key) data[key] = call.arguments['value'] as String;
        if (loseReply && key == _record) throw PlatformException(code: 'lost');
      case 'delete':
        deletes.add(key);
        if (ignored != key) data.remove(key);
      default:
        fail('Unexpected storage method');
    }
    return null;
  }

  void checkClear() {
    expect(data.containsKey(_email), isFalse);
    expect(data.containsKey(_token), isFalse);
    expect(jsonDecode(data[_record]!), {'generation': 2, 'state': 'revoked'});
    expect(data.length, _settings.length + 1);
    for (final entry in _settings.entries) {
      expect(data[entry.key], entry.value);
    }
  }

  void replaceAccount() {
    data[_email] = 'later@example.invalid';
    data[_token] = 'later';
    data[_record] = jsonEncode({
      'state': 'active',
      'generation': 3,
      'email': data[_email],
      'token': data[_token],
    });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final sessions = AccountSessions.platform;
  late _Keychain store;
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    store = _Keychain();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, store.handle);
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  Future<String?> neverVerify(String _, String _) async =>
      fail('Revoked credentials reached verification');

  for (final fault in [
    'commit',
    'throw-$_email',
    'throw-$_token',
    'ignore-$_email',
    'ignore-$_token',
  ]) {
    test('retry confirms erasure after $fault', () async {
      final attempt = await sessions.begin();
      await sessions.activate(attempt, _pair[_email]!, _pair[_token]!);
      sessions.acknowledge(attempt);
      store.loseReply = fault == 'commit';
      store.before = (method, key) {
        if (method == 'delete' && fault == 'throw-$key') {
          throw PlatformException(code: 'interrupted');
        }
      };
      if (fault.startsWith('ignore-')) store.ignored = fault.substring(7);
      await expectLater(
        sessions.revoke(),
        fault.startsWith('ignore-')
            ? throwsStateError
            : throwsA(isA<PlatformException>()),
      );
      expect(store.data[_record], _revoked);
      final remaining = [_email, _token].where(store.data.containsKey).toList();
      expect(remaining, isNotEmpty);
      await expectLater(sessions.begin(), throwsStateError);
      store.loseReply = false;
      store.before = null;
      store.ignored = null;
      store.deletes.clear();
      await sessions.revoke();
      expect(await sessions.restore(neverVerify), isNull);
      expect((await sessions.begin()).generation, 2);
      expect(store.deletes, remaining);
      store.checkClear();
    });
  }

  test('lost marker write never authorizes key deletion', () async {
    store.ignored = _record;
    await expectLater(sessions.revoke(), throwsStateError);
    expect(store.deletes, isEmpty);
    expect(store.data.keys, [..._settings.keys, ..._pair.keys]);
    store.ignored = null;
    await sessions.revoke();
    expect(store.deletes, [_email, _token]);
  });

  test(
    'legacy and active restore then interrupted expiry stay closed until retry',
    () async {
      var verifies = 0;
      Future<String?> verify(String email, String token) async {
        verifies++;
        expect(email == _pair[_email] && token == _pair[_token], isTrue);
        return verifies < 3 ? 'profile' : null;
      }

      expect(await sessions.restore(verify), 'profile');
      expect(await sessions.restore(verify), 'profile');
      store.ignored = _token;
      await expectLater(sessions.restore(verify), throwsStateError);
      await expectLater(sessions.restore(neverVerify), throwsStateError);
      await expectLater(sessions.begin(), throwsStateError);
      expect(store.data.containsKey(_token), isTrue);
      store.ignored = null;
      expect(await sessions.restore(neverVerify), isNull);
      expect(verifies, 3);
      store.checkClear();
    },
  );

  test(
    'a new login waits for cleanup and inspection waits for activation',
    () async {
      store.data[_record] = _revoked;
      final deleting = Completer<void>(), release = Completer<void>();
      final writing = Completer<void>(), finish = Completer<void>();
      store.before = (method, key) async {
        if (method == 'delete' && key == _token) {
          deleting.complete();
          await release.future;
        }
        if (method == 'write' && key == _token) {
          writing.complete();
          await finish.future;
        }
      };
      final cleanup = sessions.isNewInstallation;
      await deleting.future.timeout(const Duration(seconds: 3));
      final begin = sessions.begin();
      release.complete();
      expect(await cleanup, isFalse);
      final attempt = await begin;
      store.checkClear();
      final login = sessions.activate(attempt, 'new@example.invalid', 'new');
      await writing.future.timeout(const Duration(seconds: 3));
      final inspection = sessions.active();
      finish.complete();
      final owner = await login;
      sessions.acknowledge(attempt);
      expect(await inspection == owner, isTrue);
      await expectLater(sessions.revoke(expected: 1), throwsStateError);
      expect(await sessions.active() == owner, isTrue);
      expect(owner.generation, 3);
      expect(store.deletes, [_email, _token]);
    },
  );

  test('a pending retry cannot revoke a newer accepted generation', () async {
    final attempt = await sessions.begin();
    await sessions.activate(attempt, _pair[_email]!, _pair[_token]!);
    sessions.acknowledge(attempt);
    store.ignored = _token;
    await expectLater(sessions.revoke(), throwsStateError);
    store.ignored = null;
    store.deletes.clear();
    store.replaceAccount();
    await expectLater(sessions.revoke(), throwsStateError);
    expect(store.deletes, isEmpty);
    expect((await sessions.active()).generation, 3);
  });

  for (final boundary in [0, 1, 2]) {
    test(
      'changed marker after $boundary deletes stops stale recovery',
      () async {
        store.data[_record] = _revoked;
        var inspected = false;
        store.before = (method, key) {
          if (method == 'read' && key == _record) {
            if (inspected && store.deletes.length == boundary) {
              store.replaceAccount();
            }
            inspected = true;
          }
        };
        await expectLater(sessions.restore(neverVerify), throwsStateError);
        store.before = null;
        expect(store.deletes.length, boundary);
        expect((await sessions.active()).generation, 3);
      },
    );
  }
}
