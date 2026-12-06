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

class _Permission extends Fake implements NotificationSettings {
  _Permission(this.authorizationStatus);
  @override
  final AuthorizationStatus authorizationStatus;
}

class HeldMessaging extends FirebaseMessagingPlatform {
  final ids = StreamController<String>.broadcast(sync: true);
  final started = Completer<void>();
  final settings = <bool>[];
  int permissions = 0;
  var permission = AuthorizationStatus.authorized;
  int registrations = 0;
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
    registrations++;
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
    return _Permission(permission);
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  test('duplicate setting checks with denied permission release one existing association and suppress foreground notification', () async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    final messaging = HeldMessaging();
    addTearDown(messaging.ids.close);
    addTearDown(messaging.releases.close);
    FirebaseMessagingPlatform.instance = messaging;
    SharedPreferences.setMockInitialValues({'commentNotification': true});
    final store = <String, String>{
      PushRegistration.key: jsonEncode({'state':'released'}),
    };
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
        final granting = fcmSetting();
        await messaging.started.future.timeout(const Duration(seconds: 3));
        expect(messaging.ids.hasListener, isTrue);
        messaging.ids.add('lab-installation');
        await granting;
        expect(store['sdb_fcm_token'], 'lab-installation');
        final sentAt = DateTime.now();
        RemoteMessage message(String id) => RemoteMessage(messageId: id, sentTime: sentAt,
          notification: const RemoteNotification(title: 'queued-synthetic', android: AndroidNotification()));
        await presentForegroundMessage(message('before'));
        expect(notices.where((method) => method == 'show').length, 1);
        messaging.permission = AuthorizationStatus.denied;
        await Future.wait([fcmSetting(), fcmSetting()]);
        expect(messaging.permissions, 2);
        await fcmSetting();
        await presentForegroundMessage(message('after'));
        messaging.ids.add('lab-obsolete-fid');
        expect(messaging.registrations, 1);
        expect(messaging.settings, [true, false]);
        expect(messaging.unregisterCalls, 1);
        expect(messaging.ids.hasListener, isFalse);
        expect(messaging.permissions, 3);
        expect(messaging.releases.hasListener, isFalse);
        expect(patches, ['lab-installation', '']);
        expect(store['sdb_fcm_token'], isNull);
        expect(jsonDecode(store[PushRegistration.key]!)['state'], 'released');
        expect(notices.where((method) => method == 'show').length, 1);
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
