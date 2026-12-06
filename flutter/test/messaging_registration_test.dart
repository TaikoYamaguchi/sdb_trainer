import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sdb_trainer/src/utils/firebase_fcm.dart';

void main() {
  test('waits for registration and its installation ID, including a synchronous callback', () async {
    final events = StreamController<String>.broadcast(sync: true);
    final release = Completer<void>();
    final result = registeredInstallationId(events.stream, () {
      events.add('synthetic-installation');
      return release.future;
    });
    release.complete();
    expect(await result, 'synthetic-installation');
    expect(events.hasListener, isFalse);
    await events.close();
  });

  test('registration failure propagates and releases the listener', () async {
    final events = StreamController<String>.broadcast();
    await expectLater(
      registeredInstallationId(events.stream, () async {
        throw StateError('synthetic provider error');
      }),
      throwsStateError,
    );
    expect(events.hasListener, isFalse);
    await events.close();
  });

  test(
    'registration timeout covers the platform acknowledgement after an ID',
    () async {
      final events = StreamController<String>.broadcast(sync: true);
      final pending = Completer<void>();
      await expectLater(
        registeredInstallationId(events.stream, () {
          events.add('synthetic-installation');
          return pending.future;
        }, timeout: const Duration(milliseconds: 25)),
        throwsA(isA<TimeoutException>()),
      );
      expect(events.hasListener, isFalse);
      pending.complete();
      await events.close();
    },
  );
}
