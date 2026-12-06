import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

class MemoryStore {
  SessionSnapshot snapshot = (generation: 0, state: 'legacy', email: 'prior@example.invalid', token: 'synthetic');
  final settings = {'sdb_theme':'dark', 'sdb_HomeExList':'["squat"]'};
  bool failWrite = false;
  bool corruptAck = false;
  Future<SessionSnapshot> call(String method, Map<String,Object> args) async {
    if (method == 'sessionSnapshot') return snapshot;
    if (failWrite || args['generation'] != snapshot.generation) throw StateError('Retry operation');
    final active = method == 'activateSession';
    snapshot = (generation: snapshot.generation + 1, state: active ? 'active' : 'revoked',
      email: args['email'] as String?, token: args['token'] as String?);
    return corruptAck ? (generation: 99, state: 'revoked', email: null, token: null) : snapshot;
  }
}

void main() {
  test('an old pair becomes active only after an accepted restore and survives a new controller', () async {
    final store = MemoryStore();
    final app = AccountSessions(store.call);
    final verified = Completer<String?>();
    final restore = app.restore((email, token) => verified.future);
    expect(store.snapshot.state, 'legacy');
    verified.complete('profile');
    expect(await restore, 'profile');
    expect(store.snapshot.state, 'active');
    final cold = AccountSessions(store.call);
    expect(await cold.restore((e,t) async => e), 'prior@example.invalid');
    expect(store.snapshot.generation, 1);
    expect(store.settings['sdb_theme'], 'dark');
  });
  test('a transient verification error preserves the old store and an expired session clears only account fields', () async {
    final store = MemoryStore();
    final app = AccountSessions(store.call);
    await expectLater(app.restore((_,_) => Future<String?>.error(StateError('network'))), throwsStateError);
    expect(store.snapshot.state, 'legacy');
    expect(await app.restore<String>((_,_) async => null), isNull);
    expect(store.snapshot, (generation: 1, state: 'revoked', email: null, token: null));
    expect(store.settings, {'sdb_theme':'dark', 'sdb_HomeExList':'["squat"]'});
    final cold = AccountSessions(store.call);
    expect(await cold.restore<String>((_,_) => fail('revoked account reached backend')), isNull);
  });
  test('logout supersedes an exchange already awaiting the provider or server', () async {
    final store = MemoryStore();
    final app = AccountSessions(store.call);
    final stale = await app.begin();
    await app.revoke();
    await expectLater(app.activate(stale, 'a@example.invalid','later'), throwsStateError);
    expect(store.snapshot.state, 'revoked');
    final attempt = await app.begin();
    expect((await app.activate(attempt,'new@example.invalid','accepted')).email, 'new@example.invalid');
  });
  test('failed clear keeps login closed until retry confirms a durable revoked record', () async {
    final store = MemoryStore()..failWrite = true;
    final app = AccountSessions(store.call);
    await expectLater(app.revoke(), throwsStateError);
    await expectLater(app.begin(), throwsStateError);
    expect(store.snapshot.state, 'legacy');
    store.failWrite = false;
    expect(await app.restore<String>((_,_) => fail('unconfirmed sign-out escaped')), isNull);
    expect(store.snapshot.state, 'revoked');
    expect(store.settings['sdb_HomeExList'], '["squat"]');
  });
  test('mismatched acknowledgement fails even when the native method returned success', () async {
    final store = MemoryStore()..corruptAck = true;
    final app = AccountSessions(store.call);
    final attempt = await app.begin();
    await expectLater(app.activate(attempt, 'user@example.invalid', 'accepted'), throwsStateError);
  });
  test('restore binds the accepted bearer to the requested email and distinguishes server outages', () async {
    const email = 'prior@example.invalid';
    final token = 'x.${base64Url.encode(utf8.encode(jsonEncode({'sub': 'different@example.invalid'})))}.x';
    for (final status in [200,401,503]) {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.host, 'session.invalid');
        expect(request.headers['Authorization'], 'Bearer $token');
        return http.Response('{}', status);
      });
      final check = UserService.verifySession(email,token,baseUrl:'https://session.invalid',client:client);
      if (status == 503) {
        await expectLater(check, throwsStateError);
      } else {
        expect(await check, isNull);
      }
    }
  });
}
