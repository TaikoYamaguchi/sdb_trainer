import 'dart:async';
import 'dart:convert';

import 'package:firebase_analytics_platform_interface/firebase_analytics_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/login/login.dart';
import 'package:sdb_trainer/providers/bodystate.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/famous.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/notification.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/userpreference.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:shared_preferences/shared_preferences.dart';

const email = 'prior@example.invalid';
final userJson = {
  'id': 1,
  'email': email,
  'username': 'prior',
  'nickname': 'prior',
  'height': 170.0,
  'weight': 65.0,
  'height_unit': 'cm',
  'weight_unit': 'kg',
  'is_active': true,
  'is_superuser': false,
  'isMan': true,
  'level': 0,
  'point': 0,
  'history_cnt': 0,
  'created_at': '2026-01-01',
  'like': [],
  'liked': [],
  'image': '',
  'dislike': [],
  'disliked': [],
  'selfIntroduce': '',
  'favor_exercise': [],
  'body_stats': [
    {
      'date': '2026-01-01',
      'weight': 65.0,
      'height': 170.0,
      'weight_goal': 65.0,
      'height_goal': 170.0,
    },
  ],
};

class SilentUser extends UserdataProvider {
  @override
  getUsersFriendsAll() async {}
  @override
  getFriendsdata() {}
}

class SilentHistory extends HistorydataProvider {
  @override
  getdata() async {}
  @override
  getHistorydataAll() {}
  @override
  getCommentAll() {}
  @override
  getFriendsHistorydata() {}
}

class SilentExercise extends ExercisesdataProvider {
  @override
  getdata() async {}
}

class SilentWorkout extends WorkoutdataProvider {
  @override
  getdata() {}
}

class SilentFamous extends FamousdataProvider {
  @override
  getdata() {}
}

class SilentNotices extends NotificationdataProvider {
  @override
  getdata() async {}
}

class SilentPrefs extends PrefsProvider {
  @override
  getprefs() async {}
  @override
  getAlarmPrefs() async {}
  @override
  getSystemNotification() async {}
}

class BoundaryAnalytics extends FirebaseAnalyticsPlatform {
  String? userId;
  final boundary = Completer<void>();
  @override
  FirebaseAnalyticsPlatform delegateFor({
    required FirebaseApp app,
    Map<String, dynamic>? webOptions,
  }) => this;
  @override
  Future<void> setUserId({String? id, AnalyticsCallOptions? callOptions}) {
    userId = id;
    return boundary.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'real email button and repository publish verified account and protected tab before FCM',
    (tester) async {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
      final analytics = BoundaryAnalytics();
      FirebaseAnalyticsPlatform.instance = analytics;
      SharedPreferences.setMockInitialValues({});
      final store = <String, String>{
        'sdb_HomeExList': '["벤치 프레스"]',
        'sdb_theme': 'lab-dark',
      };
      Map<String, Object?> record = {'generation': 0, 'state': 'empty'};
      final before = Map<String, String>.of(store);
      final methods = <String>[];
      const secure = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(secure, (
        c,
      ) async {
        methods.add(c.method);
        if (c.method == 'read') return store[c.arguments['key']];
        if (c.method == 'write') {
          store[c.arguments['key']] = c.arguments['value'];
          return null;
        }
        if (c.method == 'activateSession') {
          if (c.arguments['generation'] != 0)
            throw StateError('unexpected generation');
          record = {
            'generation': 1,
            'state': 'active',
            'email': c.arguments['email'],
            'token': c.arguments['token'],
          };
          store['sdb_email'] = c.arguments['email'];
          store['sdb_token'] = c.arguments['token'];
        }
        return record;
      });
      final accounts = SilentUser(),
          login = LoginPageProvider(),
          body = BodyStater();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LoginPageProvider>.value(value: login),
            ChangeNotifierProvider<UserdataProvider>.value(value: accounts),
            ChangeNotifierProvider<BodyStater>.value(value: body),
            ChangeNotifierProvider<RoutineTimeProvider>(
              create: (_) => RoutineTimeProvider(),
            ),
            ChangeNotifierProvider<PrefsProvider>(create: (_) => SilentPrefs()),
            ChangeNotifierProvider<HistorydataProvider>(
              create: (_) => SilentHistory(),
            ),
            ChangeNotifierProvider<ExercisesdataProvider>(
              create: (_) => SilentExercise(),
            ),
            ChangeNotifierProvider<WorkoutdataProvider>(
              create: (_) => SilentWorkout(),
            ),
            ChangeNotifierProvider<FamousdataProvider>(
              create: (_) => SilentFamous(),
            ),
            ChangeNotifierProvider<NotificationdataProvider>(
              create: (_) => SilentNotices(),
            ),
          ],
          child: MaterialApp(
            home: Consumer<LoginPageProvider>(
              builder: (_, log, __) => log.isLogin
                  ? const Scaffold(body: Text('protected'))
                  : const LoginPage(isUpdateNeeded: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('이메일로 로그인 하기'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, email);
      await tester.enterText(find.byType(TextFormField).last, 'synthetic');
      final calls = <String>[];
      final token =
          'test.${base64Url.encode(utf8.encode(jsonEncode({'sub': email})))}.test';
      final action = tester
          .widget<TextButton>(find.widgetWithText(TextButton, '로그인'))
          .onPressed!;
      http.runWithClient(
        action,
        () => MockClient((req) async {
          if (req.url.host != '127.0.0.1')
            throw StateError('unexpected mock host');
          calls.add('${req.method} ${req.url.path}');
          if (req.method == 'POST' && req.url.path == '/api/token')
            return http.Response(jsonEncode({'access_token': token}), 200);
          if (req.method == 'PATCH' &&
              req.url.path.endsWith(email) &&
              req.headers['authorization'] == 'Bearer ' + token)
            return http.Response(jsonEncode(userJson), 200);
          throw StateError('unexpected mock request');
        }),
      );
      await tester.pumpAndSettle();
      expect(calls, ['POST /api/token', 'PATCH /api/user/$email']);
      expect(methods.where((m) => m == 'activateSession').length, 1);
      expect(record['state'], 'active');
      expect(store['sdb_token'], token);
      expect(store['sdb_email'], email);
      expect(store['sdb_HomeExList'], before['sdb_HomeExList']);
      expect(store['sdb_theme'], before['sdb_theme']);
      expect(analytics.userId, email);
      expect(accounts.userdata.email, email);
      expect(body.bodystate, 1);
      expect(find.text('protected'), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);
    },
  );
}
