import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';

typedef SessionSnapshot = ({int generation, String state, String? email, String? token});
typedef SessionAttempt = ({int epoch, int generation});
typedef AccountOperation = Future<SessionSnapshot> Function(String method, Map<String, Object> arguments);

SessionSnapshot _snapshot(Map<Object?, Object?> value) {
  final generation = value['generation'];
  final state = value['state'];
  final email = value['email'];
  final token = value['token'];
  if (generation is! int || generation < 0 ||
      !{'empty','legacy','incomplete','active','revoked'}.contains(state)) {
    throw const FormatException('Invalid session record');
  }
  if (state == 'legacy' || state == 'active') {
    if (email is! String || email.isEmpty || token is! String || token.isEmpty) {
      throw const FormatException('Incomplete account pair');
    }
    return (generation: generation, state: state as String, email: email, token: token);
  }
  if (email != null || token != null) throw const FormatException('Unexpected account fields');
  return (generation: generation, state: state as String, email: null, token: null);
}

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _record = '_supero_account_v1';
Future<SessionSnapshot> _platform(String method, Map<String, Object> args) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    final reply = await _channel.invokeMapMethod<Object?, Object?>(method, args);
    if (reply == null) throw StateError('Missing storage acknowledgement');
    return _snapshot(reply);
  }
  // Keep the existing Keychain store and account keys on other mobile platforms.
  Future<SessionSnapshot> inspect() async {
    final raw = await appStorage.read(key: _record);
    final email = await appStorage.read(key: 'sdb_email');
    final token = await appStorage.read(key: 'sdb_token');
    if (raw != null) {
      final record = _snapshot(jsonDecode(raw) as Map<String, dynamic>);
      if (record.state == 'revoked') return record;
      if (record.state != 'active' || record.email != email || record.token != token) {
        throw StateError('Unconfirmed account record');
      }
      return record;
    }
    final state = email == null && token == null ? 'empty'
        : email != null && email.isNotEmpty && token != null && token.isNotEmpty ? 'legacy' : 'incomplete';
    return _snapshot({'generation': 0, 'state': state,
      if (state == 'legacy') 'email': email, if (state == 'legacy') 'token': token});
  }
  final before = await inspect();
  if (method == 'sessionSnapshot') return before;
  if (args['generation'] != before.generation) throw StateError('Session changed');
  final activate = method == 'activateSession';
  if (!activate && method != 'revokeSession') throw UnsupportedError(method);
  final record = {'generation': before.generation + 1, 'state': activate ? 'active' : 'revoked',
    if (activate) 'email': args['email']!, if (activate) 'token': args['token']!};
  final next = _snapshot(record);
  if (activate) {
    await appStorage.write(key: 'sdb_email', value: next.email);
    await appStorage.write(key: 'sdb_token', value: next.token);
  }
  await appStorage.write(key: _record, value: jsonEncode(record));
  if (!activate) {
    await appStorage.delete(key: 'sdb_email');
    await appStorage.delete(key: 'sdb_token');
    if (await appStorage.read(key: 'sdb_email') != null || await appStorage.read(key: 'sdb_token') != null) {
      throw StateError('Incomplete sign-out');
    }
  }
  return inspect();
}

class AccountSessions {
  AccountSessions(this._operation);
  static final platform = AccountSessions(_platform);
  final AccountOperation _operation;
  Future<void> _tail = Future.value();
  int _epoch = 0;
  bool _revocationPending = false;

  bool current(int epoch) => !_revocationPending && epoch == _epoch;
  int get epoch => _epoch;
  void _check(int epoch) {
    if (!current(epoch)) throw StateError('Session attempt superseded');
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<SessionSnapshot> _read() => _operation('sessionSnapshot', const {});

  Future<SessionAttempt> begin() {
    if (_revocationPending) return Future.error(StateError('Sign-out pending'));
    final epoch = ++_epoch;
    return _serialized(() async {
      _check(epoch);
      final before = await _read();
      _check(epoch);
      return (epoch: epoch, generation: before.generation);
    });
  }

  Future<SessionSnapshot> activate(SessionAttempt attempt, String email, String token) =>
    _serialized(() async {
      _check(attempt.epoch);
      if (email.isEmpty || token.isEmpty) throw const FormatException('Incomplete login');
      final reply = await _operation('activateSession',
          {'generation': attempt.generation, 'email': email, 'token': token});
      final durable = await _read();
      _check(attempt.epoch);
      if (reply != durable || durable.state != 'active' || durable.generation != attempt.generation + 1 ||
          durable.email != email || durable.token != token) throw StateError('Unconfirmed login');
      return durable;
    });

  Future<T?> restore<T extends Object>(Future<T?> Function(String, String) verify) async {
    if (_revocationPending) {
      await revoke();
      return null;
    }
    final epoch = ++_epoch;
    final before = await _serialized(_read);
    _check(epoch);
    if (before.state == 'revoked' || before.state == 'empty') return null;
    if (before.state == 'incomplete') {
      await revoke(expected: before.generation);
      return null;
    }
    final profile = await verify(before.email!, before.token!);
    _check(epoch);
    if (profile == null) {
      await revoke(expected: before.generation);
      return null;
    }
    if (before.state == 'legacy') {
      await activate((epoch: epoch, generation: before.generation), before.email!, before.token!);
    } else if (await _serialized(_read) != before) {
      throw StateError('Session changed during restore');
    }
    _check(epoch);
    return profile;
  }

  Future<void> revoke({int? expected}) {
    final epoch = ++_epoch;
    _revocationPending = true;
    return _serialized(() async {
      final before = await _read();
      if (expected != null && expected != before.generation) throw StateError('Session changed before sign-out');
      final after = await _operation('revokeSession', {'generation': before.generation});
      final durable = await _read();
      if (after != durable || after.state != 'revoked' || after.generation != before.generation + 1) {
        throw StateError('Unconfirmed sign-out');
      }
      if (_epoch == epoch) _revocationPending = false;
    });
  }
}
