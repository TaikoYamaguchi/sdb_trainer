import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdb_trainer/providers/routinetime.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const secure = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const alerts = MethodChannel('dexterous.com/flutter/local_notifications');

  test('two pending starts share one ticker and a refused cancellation is recovered at restart', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final store = <String, String>{};
    final calls = <String>[];
    final reachedStart = Completer<void>();
    final releaseStart = Completer<void>();
    var failCancel = true;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(secure, (call) async {
      final key = call.arguments['key'] as String;
      if (call.method == 'read') return store[key];
      if (call.method == 'delete') { store.remove(key); return null; }
      expect(call.method, 'write');
      if (key == 'sdb_isStart' && call.arguments['value'] == 'true') {
        reachedStart.complete();
        await releaseStart.future;
      }
      store[key] = call.arguments['value'];
      return null;
    });
    binding.defaultBinaryMessenger.setMockMethodCallHandler(alerts, (call) async {
      calls.add(call.method);
      expect(call.arguments['id'], 0);
      if (call.method == 'cancel' && failCancel) {
        failCancel = false;
        throw PlatformException(code: 'fixture_unavailable');
      }
      return null;
    });
    final clock = RoutineTimeProvider();
    final first = clock.routinecheck(4);
    await reachedStart.future;
    final second = clock.routinecheck(4);
    expect(identical(first, second), isTrue);
    releaseStart.complete();
    await Future.wait([first, second]);
    expect(clock.isstarted, isTrue);
    expect(store['sdb_isStart'], 'true');
    expect(calls, ['show']);
    await expectLater(clock.routinecheck(4), throwsA(isA<PlatformException>()));
    expect(store['sdb_timer_cancel_pending'], 'true');
    clock.dispose();

    final restored = RoutineTimeProvider();
    await restored.routineInitialCheck();
    await restored.routineInitialCheck();
    expect(restored.isstarted, isFalse);
    expect(store['sdb_timer_cancel_pending'], isNull);
    expect(calls, ['show', 'cancel', 'cancel']);
    restored.dispose();
  });
}
