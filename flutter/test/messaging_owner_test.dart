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

import 'messaging_opt_out_test.dart' show HeldMessaging;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'a queued foreground alert belongs to the durable registration generation',
    () async {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
      final messaging = HeldMessaging();
      addTearDown(messaging.ids.close);
      FirebaseMessagingPlatform.instance = messaging;
      SharedPreferences.setMockInitialValues({'commentNotification': true});
      var generation = 3;
      final store = <String, String>{PushRegistration.key: '{"state":"released"}'};
      final notices = <String>[];
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (m) async {
          if (m.method == 'read') return store[m.arguments['key']];
          if (m.method == 'write') {
            store[m.arguments['key']] = m.arguments['value'];
            return null;
          }
          expect(m.method, 'sessionSnapshot');
          return {
            'generation': generation,
            'state': 'active',
            'email': email,
            'token': 'lab-account',
          };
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
          final setup = fcmSetting();
          await messaging.started.future.timeout(const Duration(seconds: 3));
          messaging.ids.add('lab-installation');
          await setup;
          final message = RemoteMessage(messageId: 'fixture', sentTime: DateTime.now(),
            notification: const RemoteNotification(
              title: 'synthetic',
              android: AndroidNotification(),
            ),
          );
          await presentForegroundMessage(message);
          expect(notices.where((m) => m == 'show'), hasLength(1));
          generation++;
          await presentForegroundMessage(message);
          expect(notices.where((m) => m == 'show'), hasLength(1));
        },
        () => MockClient((request) async {
          expect(request.url.host, '127.0.0.1');
          return http.Response(jsonEncode(userJson), 200);
        }),
      );
    },
  );
}
