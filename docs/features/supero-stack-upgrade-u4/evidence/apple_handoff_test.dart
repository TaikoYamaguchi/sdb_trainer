import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart' as auth;
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sign_in_with_apple_platform_interface/sign_in_with_apple_platform_interface.dart' as apple;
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

class FixtureApple extends apple.SignInWithApplePlatform {
  final selected = Completer<apple.AuthorizationCredentialAppleID>();
  int prompts = 0;
  @override
  Future<apple.AuthorizationCredentialAppleID> getAppleIDCredential({required List<apple.AppleIDAuthorizationScopes> scopes,
      apple.WebAuthenticationOptions? webAuthenticationOptions, String? nonce, String? state}) {
    prompts++;
    return selected.future;
  }
}
class FixtureUser extends Fake with MockPlatformInterfaceMixin implements auth.UserPlatform {
  @override
  String get email => 'prior@example.invalid';
}
class FixtureCredential extends auth.UserCredentialPlatform {
  FixtureCredential(auth.FirebaseAuthPlatform provider): super(auth: provider, user: FixtureUser());
}
class FixtureFirebase extends auth.FirebaseAuthPlatform {
  int handoffs = 0;
  @override
  auth.FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;
  @override
  auth.FirebaseAuthPlatform setInitialValues({String? languageCode, auth.InternalUserDetails? currentUser}) => this;
  @override
  Future<auth.UserCredentialPlatform> signInWithCredential(auth.AuthCredential credential) async {
    if (credential.providerId != 'apple.com') throw StateError('Unexpected fixture provider');
    handoffs++;
    return FixtureCredential(this);
  }
  @override
  Future<void> signOut() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Apple button receives a completed fixture credential from the provider before Firebase and local account handoff',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final sdk = FixtureApple();
      final firebase = FixtureFirebase();
      apple.SignInWithApplePlatform.instance = sdk;
      auth.FirebaseAuthPlatform.instance = firebase;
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
          widget is Image && widget.image is AssetImage && (widget.image as AssetImage).assetName.contains('apple_')),
          matching: find.byType(IconButton));
      final action = tester.widget<IconButton>(button).onPressed!;
      await http.runWithClient(() async {
        action();
        action();
        await tester.pump();
        await tester.pump();
        for (var i = 0; sdk.prompts == 0 && i < 20; i++) { await tester.pump(const Duration(milliseconds: 1)); }
        expect(sdk.prompts, 1);
        expect(calls, isEmpty);
        expect(store['_supero_account_v1'], isNull);
        sdk.selected.complete(const apple.AuthorizationCredentialAppleID(userIdentifier: 'fixture-user', givenName:'Fixture', familyName:null,
          authorizationCode:'fixture-code',email:email,identityToken:'fixture-identity',state:null));
        await tester.pumpAndSettle();
      },
        () => MockClient((req) async {
          if (req.url.host != '127.0.0.1') {
            throw StateError('unexpected mock host');
          }
          calls.add('${req.method} ${req.url.path}');
          if (req.method == 'POST' && firebase.handoffs == 1 && sdk.selected.isCompleted) {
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
      expect(firebase.handoffs, 1);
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
