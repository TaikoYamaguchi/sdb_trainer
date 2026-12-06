import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_messaging_platform_interface/firebase_messaging_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sdb_trainer/src/utils/firebase_fcm.dart';
import 'package:sdb_trainer/src/utils/push_registration.dart';

import 'fixtures/synthetic_profile.dart';

class _Granted extends Fake implements NotificationSettings {
  @override
  AuthorizationStatus get authorizationStatus => AuthorizationStatus.authorized;
}

class HeldMessaging extends FirebaseMessagingPlatform {
  final ids = StreamController<String>.broadcast(sync: true);
  final started = Completer<void>();
  final settings = <bool>[];
  int permissions = 0;
  int unregisterCalls = 0;
  final releases = StreamController<String>.broadcast(sync: true);
  @override
  Stream<String> get onUnregistered => releases.stream;
  @override
  Future<void> setAutoInitEnabled(bool enabled) async {}
  @override
  Future<void> unregister() async {
    unregisterCalls++;
    releases.add('lab-installation');
  }
  @override
  FirebaseMessagingPlatform delegateFor({required FirebaseApp app}) => this;
  @override
  FirebaseMessagingPlatform setInitialValues({bool? isAutoInitEnabled}) => this;
  @override
  Stream<String> get onRegistered => ids.stream;
  @override
  Future<void> register({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async {
    started.complete();
  }

  @override
  Future<void> setForegroundNotificationPresentationOptions({
    bool alert = false,
    bool badge = false,
    bool sound = false,
  }) async {
    settings.add(alert);
  }

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async {
    permissions++;
    return _Granted();
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  test('opting out during registration keeps the token cleared and suppresses queued Android alerts', () async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    final messaging = HeldMessaging();
    addTearDown(messaging.ids.close);
    FirebaseMessagingPlatform.instance = messaging;
    SharedPreferences.setMockInitialValues({'commentNotification': true});
    final prefs = await SharedPreferences.getInstance();
    final store = <String, String>{PushRegistration.key: '{"state":"released"}'};
    final notices = <String>[];
    final patches = <String>[];
    final active = <String, Object?>{
      'generation': 4,
      'state': 'active',
      'email': email,
      'token': 'lab-account',
    };
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (m) async {
        switch (m.method) {
          case 'sessionSnapshot':
            return active;
          case 'read':
            return store[m.arguments['key']];
          case 'write':
            store[m.arguments['key']] = m.arguments['value'];
            return null;
          case 'delete':
            store.remove(m.arguments['key']);
            return null;
          default:
            throw StateError(m.method);
        }
      },
    );
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (m) async {
        notices.add(m.method);
        return null;
      },
    );
    await http.runWithClient(
      () async {
        final first = fcmSetting();
        await messaging.started.future.timeout(const Duration(seconds: 3));
        await prefs.setBool('commentNotification', false);
        await fcmSetting();
        expect(patches, ['']);
        expect(store['sdb_fcm_token'], isNull);
        expect(jsonDecode(store[PushRegistration.key]!)['state'], 'released');
        await presentForegroundMessage(
          const RemoteMessage(
            notification: RemoteNotification(
              title: 'queued-synthetic',
              android: AndroidNotification(),
            ),
          ),
        );
        messaging.ids.add('lab-obsolete-fid');
        await first;
        expect(messaging.settings, [false]);
        expect(messaging.unregisterCalls, 1);
        expect(messaging.ids.hasListener, isFalse);
        expect(messaging.permissions, 1);
        expect(prefs.getBool('commentNotification'), isFalse);
        expect(patches, ['']);
        expect(store['sdb_fcm_token'], isNull);
        expect(jsonDecode(store[PushRegistration.key]!)['state'], 'released');
        expect(notices, isNot(contains('show')));
      },
      () => MockClient((request) async {
        expect(request.url.host, '127.0.0.1');
        expect(request.headers['authorization'], 'Bearer lab-account');
        patches.add(jsonDecode(request.body)['fcm_token']);
        return http.Response(jsonEncode(userJson), 200);
      }),
    );
  });
}
