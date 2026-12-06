import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart' as kakao;
import 'login_success_test.dart' show SilentUser, SilentHistory, SilentExercise, SilentWorkout, SilentFamous, SilentNotices, SilentPrefs, BoundaryAnalytics;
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

class FixturePlatform extends Fake implements kakao.CommonPlatform {
  @override
  Future<kakao.PlatformData> getPlatformData() async => kakao.PlatformData(
    platformId: Uint8List.fromList(List.filled(16, 1)), origin: 'fixture',
    kaHeader: 'fixture', appVer: '1', packageName: 'invalid.example.fixture');
}

class FixtureTokens extends Fake implements kakao.TokenManager {
  @override
  Future<kakao.OAuthToken?> getToken() async =>
    kakao.OAuthToken('fixture-sdk-session', DateTime.now().add(const Duration(hours: 1)), null, null, null);
}

class FixtureKakao extends Fake implements kakao.KakaoHttpClient {
  final accepted = Completer<void>();
  final requests = <String>[];
  @override
  Future<kakao.KakaoResponse> get(String path, {Map<String,dynamic>? queryParameters, Map<String,dynamic>? headers}) async {
    requests.add(path);
    if (path == '/v1/user/access_token_info') {
      await accepted.future;
      return kakao.KakaoResponse(statusCode: 200, data: {'app_id': 1, 'id': 2, 'expires_in': 3600}, headers: {});
    }
    if (path == '/v2/user/me' && accepted.isCompleted) {
      return kakao.KakaoResponse(statusCode: 200, data: {'id': 2, 'kakao_account': {'email': email, 'name':'Fixture'}}, headers: {});
    }
    throw StateError('unexpected fixture provider request');
  }
}
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Kakao button waits for the SDK to confirm a returning fixture account before publishing the verified profile',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      final sdk = FixtureKakao();
      await kakao.KakaoSdk.init(nativeAppKey: 'fixture-only', platformProvider: FixturePlatform());
      kakao.KakaoAuthHttpClientFactory.kauthApi = sdk;
      kakao.KakaoAuthHttpClientFactory.authApi = sdk;
      kakao.TokenManagerProvider.instance.manager = FixtureTokens();
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
      final analytics = BoundaryAnalytics();
      FirebaseAnalyticsPlatform.instance = analytics;
      SharedPreferences.setMockInitialValues({});
      final store = <String, String>{
        'sdb_HomeExList': '["벤치 프레스"]',
        'sdb_theme': 'lab-dark',
      };
      final before = Map<String, String>.of(store);
      var commits = 0;
      const secure = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(secure, (
        c,
      ) async {

        if (c.method == 'read') return store[c.arguments['key']];
        if (c.method == 'delete') { store.remove(c.arguments['key']); return null; }
        if (c.method == 'write') {
          store[c.arguments['key']] = c.arguments['value'];
          if (c.arguments['key'] == '_supero_account_v1') commits++;
          return null;
        }
        throw StateError('Unexpected iOS storage operation');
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
      final calls = <String>[];
      final token =
          'test.${base64Url.encode(utf8.encode(jsonEncode({'sub': email})))}.test';
      final button = find.ancestor(of: find.byWidgetPredicate((widget) =>
          widget is Image && widget.image is AssetImage && (widget.image as AssetImage).assetName.contains('kakao')),
          matching: find.byType(IconButton));
      final action = tester.widget<IconButton>(button).onPressed!;
      await http.runWithClient(() async {
        action();
        action();
        await tester.pump();
        await tester.pump();
        for (var i = 0; sdk.requests.isEmpty && i < 20; i++) { await tester.pump(const Duration(milliseconds: 1)); }
        expect(sdk.requests, ['/v1/user/access_token_info']);
        expect(calls, isEmpty);
        expect(store['_supero_account_v1'], isNull);
        sdk.accepted.complete();
        await tester.pumpAndSettle();
      },
        () => MockClient((req) async {
          if (req.url.host != '127.0.0.1') {
            throw StateError('unexpected mock host');
          }
          calls.add('${req.method} ${req.url.path}');
          if (req.method == 'POST' && sdk.accepted.isCompleted && sdk.requests.last == '/v2/user/me') {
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
      expect(sdk.requests, ['/v1/user/access_token_info', '/v2/user/me']);
      debugDefaultTargetPlatformOverride = null;
      expect(calls, hasLength(2));
      expect(calls.first, startsWith('POST '));
      expect(calls.last, 'PATCH /api/user/$email');
      expect(commits, 1);
      final committed = jsonDecode(store['_supero_account_v1']!) as Map;
      expect(committed['state'], 'active');
      expect(committed['generation'], 1);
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
