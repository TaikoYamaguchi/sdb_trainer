import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/src/utils/push_registration.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_messaging_platform_interface/firebase_messaging_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/main.dart';
import 'package:sdb_trainer/providers/bodystate.dart';
import 'package:sdb_trainer/providers/historydata.dart';

class InitialMessage extends FirebaseMessagingPlatform {
  final initial = Completer<RemoteMessage?>();
  @override
  FirebaseMessagingPlatform delegateFor({required FirebaseApp app}) => this;
  @override
  FirebaseMessagingPlatform setInitialValues({bool? isAutoInitEnabled}) => this;
  @override
  Future<RemoteMessage?> getInitialMessage() => initial.future;
}

class CountingHistory extends HistorydataProvider {
  final calls = <String>[];
  @override
  getHistorydataAll() => calls.add('history');
  @override
  getCommentAll() => calls.add('comments');
  @override
  getFriendsHistorydata() => calls.add('friends');
}

class CountingTabs extends BodyStater {
  final selected = <int>[];
  @override
  change(state) => selected.add(state as int);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'initial and opened copies route once, foreground refreshes, disposal cancels listeners',
    (tester) async {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
      final messaging = InitialMessage();
      FirebaseMessagingPlatform.instance = messaging;
      SharedPreferences.setMockInitialValues({'commentNotification': true});
      final start = DateTime.now().subtract(const Duration(minutes: 2));
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (call) async {
          if (call.method == 'read' && call.arguments['key'] == PushRegistration.key) {
            return jsonEncode({'state':'active','email':'fixture@example.invalid','generation':4,'id':'fid','since':start.millisecondsSinceEpoch});
          }
          return {'state':'active','generation':4,'email':'fixture@example.invalid','token':'fixture'};
        });
      final login = LoginPageProvider();
      final history = CountingHistory();
      final tabs = CountingTabs();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: login),
            ChangeNotifierProvider<HistorydataProvider>.value(value: history),
            ChangeNotifierProvider<BodyStater>.value(value: tabs),
          ],
          child: const NotificationRoutes(child: SizedBox()),
        ),
      );
      final initial = RemoteMessage(messageId: 'synthetic-initial', sentTime: start.add(const Duration(seconds: 5)));
      FirebaseMessagingPlatform.onMessageOpenedApp.add(initial);
      await tester.pump();
      messaging.initial.complete(initial);
      await tester.pump();
      expect(tabs.selected, isEmpty);
      login.change(true);
      await tester.pump();
      await tester.pump();
      const refresh = ['history', 'comments', 'friends'];
      expect(history.calls, refresh);
      expect(tabs.selected, [2]);
      FirebaseMessagingPlatform.onMessage.add(
        RemoteMessage(messageId: 'foreground', sentTime: start.add(const Duration(seconds: 6))),
      );
      FirebaseMessagingPlatform.onMessageOpenedApp.add(
        RemoteMessage(messageId: 'other-tap', sentTime: start.add(const Duration(seconds: 7))),
      );
      await tester.pump();
      expect(history.calls, [...refresh, ...refresh, ...refresh]);
      expect(tabs.selected, [2, 2]);
      FirebaseMessagingPlatform.onMessageOpenedApp.add(RemoteMessage(messageId: 'prior-account', sentTime: start.subtract(const Duration(seconds: 1))));
      FirebaseMessagingPlatform.onMessageOpenedApp.add(const RemoteMessage(messageId: 'missing-time'));
      await tester.pump();
      expect(tabs.selected, [2, 2]);
      await tester.pumpWidget(const SizedBox());
      FirebaseMessagingPlatform.onMessage.add(initial);
      FirebaseMessagingPlatform.onMessageOpenedApp.add(initial);
      await tester.pump();
      expect(history.calls.length, 9);
      expect(tabs.selected, [2, 2]);
    },
  );
}
