import 'dart:async';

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
      final history = CountingHistory();
      final tabs = CountingTabs();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HistorydataProvider>.value(value: history),
            ChangeNotifierProvider<BodyStater>.value(value: tabs),
          ],
          child: const NotificationRoutes(child: SizedBox()),
        ),
      );
      const initial = RemoteMessage(messageId: 'synthetic-initial');
      FirebaseMessagingPlatform.onMessageOpenedApp.add(initial);
      await tester.pump();
      messaging.initial.complete(initial);
      await tester.pump();
      const refresh = ['history', 'comments', 'friends'];
      expect(history.calls, refresh);
      expect(tabs.selected, [2]);
      FirebaseMessagingPlatform.onMessage.add(
        const RemoteMessage(messageId: 'foreground'),
      );
      FirebaseMessagingPlatform.onMessageOpenedApp.add(
        const RemoteMessage(messageId: 'other-tap'),
      );
      await tester.pump();
      expect(history.calls, [...refresh, ...refresh, ...refresh]);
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
