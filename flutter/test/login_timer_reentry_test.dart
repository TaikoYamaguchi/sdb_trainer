import 'package:sdb_trainer/src/utils/util.dart' show userLogOut;
import 'package:sdb_trainer/src/utils/account_session.dart';

import 'dart:convert';

import 'package:firebase_analytics_platform_interface/firebase_analytics_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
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

import 'fixtures/synthetic_profile.dart';
import 'login_success_test.dart'
    show
        BoundaryAnalytics,
        SilentExercise,
        SilentFamous,
        SilentHistory,
        SilentNotices,
        SilentPrefs,
        SilentUser,
        SilentWorkout;

void main() {
  testWidgets(
    'visible login and its recovery notice after a refused timer display',
    (tester) async {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
      FirebaseAnalyticsPlatform.instance = BoundaryAnalytics();
      SharedPreferences.setMockInitialValues({});
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      final shows = <int>[];
      const alerts = MethodChannel('dexterous.com/flutter/local_notifications');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(alerts, (
        call,
      ) async {
        expect(call.method, 'show');
        shows.add(call.arguments['id'] as int);
        if (shows.length == 1)
          throw PlatformException(code: 'fixture_display_unavailable');
        return null;
      });
      final store = <String, String>{
        'sdb_isStart': 'true',
        'sdb_startTime': '2026-11-05T11:00:00',
        'sdb_initialRindex': '4',
      };
      Map<String, Object?> account = {'generation': 0, 'state': 'empty'};
      final token =
          'test.${base64Url.encode(utf8.encode(jsonEncode({'sub': email})))}.test';
      const secure = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(secure, (
        call,
      ) async {
        switch (call.method) {
          case 'read':
            return store[call.arguments['key']];
          case 'write':
            store[call.arguments['key']] = call.arguments['value'];
            return null;
          case 'delete':
            store.remove(call.arguments['key']);
            return null;
          case 'revokeSession':
            account = {
              'generation': (account['generation'] as int) + 1,
              'state': 'revoked',
            };
            store.remove('sdb_email');
            store.remove('sdb_token');
            break;
          case 'activateSession':
            account = {
              'generation': (account['generation'] as int) + 1,
              'state': 'active',
              'email': email,
              'token': token,
            };
            store['sdb_email'] = email;
            store['sdb_token'] = token;
        }
        return account;
      });
      final timer = RoutineTimeProvider();
      addTearDown(timer.dispose);
      final requests = <String>[];
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => LoginPageProvider()),
                ChangeNotifierProvider<UserdataProvider>(
                  create: (_) => SilentUser(),
                ),
                ChangeNotifierProvider(create: (_) => BodyStater()),
                ChangeNotifierProvider<RoutineTimeProvider>.value(value: timer),
                ChangeNotifierProvider<PrefsProvider>(
                  create: (_) => SilentPrefs(),
                ),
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
                  builder: (context, session, _) => session.isLogin
                      ? Scaffold(
                          body: Column(
                            children: [
                              const Text('protected'),
                              TextButton(
                                onPressed: () => userLogOut(context),
                                child: const Text('fixture logout'),
                              ),
                            ],
                          ),
                        )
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
          await tester.tap(find.widgetWithText(TextButton, '로그인'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(find.text('protected'), findsOneWidget);
          expect(account['state'], 'active');
          expect(requests, ['POST /api/token', 'PATCH /api/user/$email']);
          expect(timer.isstarted, true);
          expect(timer.nowonrindex, 4);
          expect(shows, [0]);
          final notice = tester.widget<SnackBar>(find.byType(SnackBar));
          expect(find.text('운동 타이머 설정을 복원하지 못했습니다.'), findsOneWidget);
          expect(notice.action, isNotNull);
          const mode = String.fromEnvironment(
            'U9_TIMER_CASE',
            defaultValue: 'retry',
          );
          if (mode == 'stale') await AccountSessions.platform.begin();
          if (mode == 'disposed') {
            await tester.pumpWidget(const SizedBox());
            notice.action!.onPressed();
          } else {
            await tester.tap(find.widgetWithText(SnackBarAction, '다시 시도'));
          }
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(shows, mode == 'retry' ? [0, 0] : [0]);
          expect(requests, ['POST /api/token', 'PATCH /api/user/$email']);
          expect(store['sdb_isStart'], 'true');
          expect(store['sdb_initialRindex'], '4');
          expect(store['sdb_startTime'], '2026-11-05T11:00:00');
          await tester.tap(find.text('fixture logout'));
          await tester.pumpAndSettle();
          expect(account['state'], 'revoked');
          expect(find.text('protected'), findsNothing);
          expect(store.containsKey('sdb_token'), isFalse);
          await tester.tap(find.text('이메일로 로그인 하기'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextFormField).first, email);
          await tester.enterText(find.byType(TextFormField).last, 'synthetic');
          await tester.tap(find.widgetWithText(TextButton, '로그인'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(find.text('protected'), findsOneWidget);
          expect(account['generation'], 3);
          expect(account['state'], 'active');
          expect(requests, [
            'POST /api/token',
            'PATCH /api/user/$email',
            'POST /api/token',
            'PATCH /api/user/$email',
          ]);
          expect(shows, [0, 0]);
          expect(timer.isstarted, isTrue);
          expect(timer.nowonrindex, 4);
          expect(store['sdb_startTime'], '2026-11-05T11:00:00');
          await tester.pumpWidget(const SizedBox());
          timer.timer1?.cancel();
        },
        () => MockClient((req) async {
          expect(req.url.host, '127.0.0.1');
          requests.add('${req.method} ${req.url.path}');
          if (req.method == 'POST' && req.url.path == '/api/token') {
            return http.Response(jsonEncode({'access_token': token}), 200);
          }
          if (req.method == 'PATCH' && req.url.path == '/api/user/$email') {
            expect(req.headers['authorization'], 'Bearer $token');
            return http.Response(jsonEncode(userJson), 200);
          }
          throw StateError('unexpected fixture request');
        }),
      );
    },
  );
}
