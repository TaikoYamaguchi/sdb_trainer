import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';

typedef SessionSnapshot = ({
  int generation,
  String state,
  String? email,
  String? token,
});
typedef SessionAttempt = ({int epoch, int generation});
typedef AccountOperation = Future<SessionSnapshot> Function(
  String method,
  Map<String, Object> arguments,
);

SessionSnapshot _snapshot(Map<Object?, Object?> value) {
  final generation = value['generation'];
  final state = value['state'];
  final email = value['email'];
  final token = value['token'];
  if (generation is! int ||
      generation < 0 ||
      !{'empty', 'legacy', 'incomplete', 'active', 'revoked'}.contains(state)) {
    throw const FormatException('Invalid session record');
  }
  if (state == 'legacy' || state == 'active') {
    if (email is! String ||
        email.isEmpty ||
        token is! String ||
        token.isEmpty) {
      throw const FormatException('Incomplete account pair');
    }
    return (
      generation: generation,
      state: state as String,
      email: email,
      token: token,
    );
  }
  if (email != null || token != null) {
    throw const FormatException('Unexpected account fields');
  }
  return (
    generation: generation,
    state: state as String,
    email: null,
    token: null,
  );
}

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _record = '_supero_account_v1';

// A committed revocation can outlive either legacy delete. Stay on the
// serialized platform queue shared with activation until erasure is confirmed.
Future<void> _finishIosRevocation(
  String raw,
  String? email,
  String? token,
) async {
  Future<void> checkOwner() async {
    if (await appStorage.read(key: _record) != raw) {
      throw StateError('Session changed during sign-out');
    }
  }

  if (email != null) {
    await checkOwner();
    await appStorage.delete(key: 'sdb_email');
  }
  if (token != null) {
    await checkOwner();
    await appStorage.delete(key: 'sdb_token');
  }
  if (await appStorage.read(key: 'sdb_email') != null ||
      await appStorage.read(key: 'sdb_token') != null) {
    throw StateError('Incomplete sign-out');
  }
  await checkOwner();
}

Future<SessionSnapshot> _platform(
  String method,
  Map<String, Object> args,
) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    final reply = await _channel.invokeMapMethod<Object?, Object?>(
      method,
      args,
    );
    if (reply == null) throw StateError('Missing storage acknowledgement');
    return _snapshot(reply);
  }
  // Keep the existing Keychain store and account keys on other mobile platforms.
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  Future<SessionSnapshot> inspect({String? expectedRevocation}) async {
    final raw = await appStorage.read(key: _record);
    if (expectedRevocation != null && raw != expectedRevocation) {
      throw StateError('Unconfirmed sign-out');
    }
    final email = await appStorage.read(key: 'sdb_email');
    final token = await appStorage.read(key: 'sdb_token');
    if (raw != null) {
      final record = _snapshot(jsonDecode(raw) as Map<String, dynamic>);
      if (record.state == 'revoked') {
        if (ios && (email != null || token != null)) {
          await _finishIosRevocation(raw, email, token);
        }
        return record;
      }
      if (record.state != 'active' ||
          record.email != email ||
          record.token != token) {
        throw StateError('Unconfirmed account record');
      }
      return record;
    }
    final state = email == null && token == null
        ? 'empty'
        : email != null && email.isNotEmpty && token != null && token.isNotEmpty
        ? 'legacy'
        : 'incomplete';
    return _snapshot({
      'generation': 0,
      'state': state,
      if (state == 'legacy') 'email': email,
      if (state == 'legacy') 'token': token,
    });
  }

  final before = await inspect();
  if (method == 'sessionSnapshot') return before;
  if (args['generation'] != before.generation) {
    throw StateError('Session changed');
  }
  final activate = method == 'activateSession';
  if (!activate && method != 'revokeSession') throw UnsupportedError(method);
  final record = {
    'generation': before.generation + 1,
    'state': activate ? 'active' : 'revoked',
    if (activate) 'email': args['email']!,
    if (activate) 'token': args['token']!,
  };
  final next = _snapshot(record);
  if (activate) {
    await appStorage.write(key: 'sdb_email', value: next.email);
    await appStorage.write(key: 'sdb_token', value: next.token);
  }
  final encoded = jsonEncode(record);
  await appStorage.write(key: _record, value: encoded);
  if (!activate) {
    if (ios) return inspect(expectedRevocation: encoded);
    await appStorage.delete(key: 'sdb_email');
    await appStorage.delete(key: 'sdb_token');
    if (await appStorage.read(key: 'sdb_email') != null ||
        await appStorage.read(key: 'sdb_token') != null) {
      throw StateError('Incomplete sign-out');
    }
  }
  return inspect();
}

class AccountSessions {
  AccountSessions(this._operation);
  static final platform = AccountSessions(_platform);
  final AccountOperation _operation;
  Future<void> Function(SessionSnapshot, bool deleted)? beforeRevoke;

  Future<bool> get isNewInstallation => _serialized(() async {
    final snapshot = await _read();
    return snapshot.state == 'empty' && snapshot.generation == 0;
  });

  final _refusals = StreamController<String>.broadcast();
  Stream<String> get refusedBearers => _refusals.stream;

  void observeResponse(int? status, String? bearer) {
    if (status == 401 && bearer != null && bearer.isNotEmpty) {
      _refusals.add(bearer);
    }
  }

  Future<void> _tail = Future.value();
  int _epoch = 0;
  bool _revocationPending = false;
  int? _expectedRevoke;
  Future<void>? _revoking;
  SessionAttempt? _provisional;
  void acknowledge(SessionAttempt attempt) {
    if (_provisional == attempt) _provisional = null;
  }

  // A route can disappear between the provider prompt, the exchange and its commit.
  void cancel(SessionAttempt attempt) {
    if (!current(attempt.epoch)) return;
    ++_epoch;
    if (_provisional == attempt) {
      _provisional = null;
      // A failed clear stays pending and is surfaced by the next restore/retry.
      revoke(expected: attempt.generation + 1).catchError((Object _) {});
    }
  }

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

  Future<bool> stillActive(SessionSnapshot expected) => _serialized(() async {
    final session = await _read();
    return !_revocationPending &&
        session.state == 'active' &&
        session == expected;
  });

  Future<SessionSnapshot> active() => _serialized(() async {
    final session = await _read();
    if (_revocationPending || session.state != 'active') {
      throw StateError('Login required');
    }
    return session;
  });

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

  Future<SessionSnapshot> activate(
    SessionAttempt attempt,
    String email,
    String token, {
    bool restoringExisting = false,
  }) => _serialized(() async {
    _check(attempt.epoch);
    if (email.isEmpty || token.isEmpty) {
      throw const FormatException('Incomplete login');
    }
    final reply = await _operation('activateSession', {
      'generation': attempt.generation,
      'email': email,
      'token': token,
    });
    final durable = await _read();
    if (reply != durable ||
        durable.state != 'active' ||
        durable.generation != attempt.generation + 1 ||
        durable.email != email ||
        durable.token != token) {
      throw StateError('Unconfirmed login');
    }
    if (!current(attempt.epoch)) {
      if (!restoringExisting && !_revocationPending) {
        // No subsequent local operation can begin until this serialized action ends.
        // The native generation check also protects a newer login from another engine.
        try {
          final cleared = await _operation('revokeSession', {
            'generation': durable.generation,
          });
          if (cleared != await _read() ||
              cleared.state != 'revoked' ||
              cleared.generation != durable.generation + 1) {
            throw StateError('Canceled login clear was not confirmed');
          }
        } catch (_) {
          _revocationPending = true;
          _expectedRevoke = durable.generation;
          rethrow;
        }
      }
      throw StateError('Session attempt superseded');
    }
    if (!restoringExisting) _provisional = attempt;
    return durable;
  });

  Future<T?> restore<T extends Object>(
    Future<T?> Function(String, String) verify, {
    void Function(SessionAttempt)? onAttempt,
  }) async {
    if (_revocationPending) {
      await revoke();
      return null;
    }
    final epoch = ++_epoch;
    final before = await _serialized(_read);
    _check(epoch);
    onAttempt?.call((epoch: epoch, generation: before.generation));
    _check(epoch);
    if (before.state == 'revoked' || before.state == 'empty') return null;
    if (before.state == 'incomplete') {
      throw StateError('Incomplete historical pair requires recovery');
    }
    final profile = await verify(before.email!, before.token!);
    _check(epoch);
    if (profile == null) {
      await revoke(expected: before.generation);
      return null;
    }
    if (before.state == 'legacy') {
      await activate(
        (epoch: epoch, generation: before.generation),
        before.email!,
        before.token!,
        restoringExisting: true,
      );
    } else if (await _serialized(_read) != before) {
      throw StateError('Session changed during restore');
    }
    _check(epoch);
    return profile;
  }

  Future<void> revoke({int? expected, bool deleted = false}) {
    final pending = _revoking;
    if (pending != null) return pending;
    _provisional = null;
    final epoch = ++_epoch;
    if (!_revocationPending) _expectedRevoke = expected;
    _revocationPending = true;
    return _revoking =
        _serialized(() async {
          final before = await _read();
          final generation = _expectedRevoke ??= before.generation;
          if (generation != before.generation &&
              !(before.generation == generation + 1 &&
                  before.state == 'revoked')) {
            // Another engine owns this generation. An old expiry or logout may never clear it.
            _revocationPending = false;
            _expectedRevoke = null;
            throw StateError('Session changed before sign-out');
          }
          if (before.generation == generation && before.state == 'active') {
            // A durable registration already identifies its owner. Its cleanup
            // can continue after logout; a plugin or network failure must never
            // keep the account bearer alive on a subsequent cold start.
            final cleaning = beforeRevoke?.call(before, deleted);
            if (cleaning != null) unawaited(cleaning.catchError((Object _) {}));
          }
          final after = before.generation == generation
              ? await _operation('revokeSession', {'generation': generation})
              : before;
          final durable = await _read();
          if (after != durable ||
              after.state != 'revoked' ||
              after.generation != generation + 1) {
            throw StateError('Unconfirmed sign-out');
          }
          if (_epoch == epoch) {
            _revocationPending = false;
            _expectedRevoke = null;
          }
        }).whenComplete(() {
          _revoking = null;
        });
  }
}
