import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sdb_trainer/providers/routinetime.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('an unreadable timer preserves all prior preferences and the active notification', () async {
    const secure = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    const notifications = MethodChannel(
      'dexterous.com/flutter/local_notifications',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(secure, (call) async {
      calls.add(call.method);
      throw PlatformException(code: 'storage_unavailable');
    });
    messenger.setMockMethodCallHandler(notifications, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(secure, null);
      messenger.setMockMethodCallHandler(notifications, null);
    });
    SharedPreferences.setMockInitialValues({});
    final timer = RoutineTimeProvider();
    await timer.getrest();
    expect(timer.userest, isFalse);
    await expectLater(
      timer.routineInitialCheck(),
      throwsA(isA<PlatformException>()),
    );
    expect(calls, ['read']);
    expect(timer.timer1, isNull);
    timer.dispose();
  });
}
