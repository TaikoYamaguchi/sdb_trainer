import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart' as google;
import 'dart:async';
import 'dart:convert';

import 'package:firebase_analytics_platform_interface/firebase_analytics_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:material_ui/material_ui.dart';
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

import 'fixtures/synthetic_profile.dart';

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

class FixtureGoogle extends google.GoogleSignInPlatform {
  final selected = Completer<google.AuthenticationResults>();
  var prompts = 0;
  var initialized = false;
  @override
  Future<void> init(google.InitParameters parameters) async { initialized = true; }
  @override
  Stream<google.AuthenticationEvent>? get authenticationEvents => null;
  @override
  Future<google.AuthenticationResults> authenticate(google.AuthenticateParameters parameters) {
    if (!initialized) throw StateError('prompt before initialization');
    prompts++;
    return selected.future;
  }
  @override
  Future<void> signOut(google.SignOutParams params) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final useGoogle in [false, true]) {
  testWidgets(
    'real ${useGoogle ? "Google" : "email"} button publishes the verified account before FCM',
    (tester) async {
      final sdk = FixtureGoogle();
      if (useGoogle) {
        final original = google.GoogleSignInPlatform.instance;
        google.GoogleSignInPlatform.instance = sdk;
        addTearDown(() => google.GoogleSignInPlatform.instance = original);
      }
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
        if (c.method == 'delete') { store.remove(c.arguments['key']); return null; }
        if (c.method == 'write') {
          store[c.arguments['key']] = c.arguments['value'];
          return null;
        }
        if (c.method == 'activateSession') {
          if (c.arguments['generation'] != 0) {
            throw StateError('unexpected generation');
          }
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
              builder: (_, log, _) => log.isLogin
                  ? const Scaffold(body: Text('protected'))
                  : const LoginPage(isUpdateNeeded: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      late final VoidCallback action;
      if (useGoogle) {
        final button = find.ancestor(of: find.byWidgetPredicate((widget) =>
            widget is Image && widget.image is AssetImage && (widget.image as AssetImage).assetName.contains('google_')),
            matching: find.byType(IconButton));
        action = tester.widget<IconButton>(button).onPressed!;
      } else {
      await tester.tap(find.text('이메일로 로그인 하기'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, email);
      await tester.enterText(find.byType(TextFormField).last, 'synthetic');
        action = tester.widget<TextButton>(find.widgetWithText(TextButton, '로그인')).onPressed!;
      }
      final calls = <String>[];
      final token =
          'test.${base64Url.encode(utf8.encode(jsonEncode({'sub': email})))}.test';
      await http.runWithClient(() async {
        action();
        action();
        if (useGoogle) {
          await tester.pump();
          await tester.pump();
          expect(sdk.prompts, 1);
          expect(calls, isEmpty);
          expect(record['state'], 'empty');
          sdk.selected.complete(const google.AuthenticationResults(
            user: google.GoogleSignInUserData(id: 'fixture-user', email: email),
            authenticationTokens: google.AuthenticationTokenData(idToken: 'fixture-identity'),
          ));
        }
        await tester.pumpAndSettle();
      },
        () => MockClient((req) async {
          if (req.url.host != '127.0.0.1') {
            throw StateError('unexpected mock host');
          }
          calls.add('${req.method} ${req.url.path}');
          if (req.method == 'POST' && (useGoogle ? sdk.prompts == 1 && sdk.selected.isCompleted : req.url.path == '/api/token')) {
            return http.Response(jsonEncode({'access_token': token}), 200);
          }
          if (req.method == 'PATCH' &&
              req.url.path.endsWith(email) &&
              req.headers['authorization'] == 'Bearer $token') {
            return http.Response(jsonEncode(userJson), 200);
          }
          throw StateError('unexpected mock request');
        }),
      );
      await tester.pumpAndSettle();
      expect(calls, hasLength(2));
      if (useGoogle) {
        expect(calls.first, startsWith('POST '));
      } else {
        expect(calls.first, 'POST /api/token');
      }
      expect(calls.last, 'PATCH /api/user/$email');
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
}
