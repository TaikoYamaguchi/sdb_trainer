import 'dart:async';
import 'dart:io';

import 'package:android_file_picker/android_file_picker.dart';
import 'package:file_picker_darwin/file_picker_darwin.dart';
import 'package:firebase_analytics_platform_interface/firebase_analytics_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/src/utils/firebaseAnalyticsService.dart';
import 'package:sdb_trainer/src/utils/provider_sessions.dart';
import 'package:sdb_trainer/src/widgets/notification_editor.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class _Platform extends WebViewPlatform {
  late _Controller controller;
  late _Delegate delegate;
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => controller = _Controller(params);
  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => delegate = _Delegate(params);
  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _View(params);
}

class _Controller extends PlatformWebViewController {
  _Controller(super.params) : super.implementation();
  final scripts = <String>[];
  String? loaded;
  Object response = true;
  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}
  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}
  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    loaded = baseUrl;
  }

  @override
  Future<void> runJavaScript(String code) async {
    scripts.add(code);
  }

  @override
  Future<Object> runJavaScriptReturningResult(String code) async => response;
}

class _Delegate extends PlatformNavigationDelegate {
  _Delegate(super.params) : super.implementation();
  late NavigationRequestCallback navigate;
  late PageEventCallback finished;
  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback callback,
  ) async {
    navigate = callback;
  }

  @override
  Future<void> setOnPageFinished(PageEventCallback callback) async {
    finished = callback;
  }
}

class _View extends PlatformWebViewWidget {
  _View(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const SizedBox();
}

class _Auth extends FirebaseAuthPlatform {
  int attempts = 0;
  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;
  @override
  FirebaseAuthPlatform setInitialValues({
    String? languageCode,
    InternalUserDetails? currentUser,
  }) => this;
  @override
  Future<void> signOut() async {
    if (++attempts == 1) throw StateError('synthetic sign-out refusal');
  }
}

class _Analytics extends FirebaseAnalyticsPlatform {
  final events = <String>[];
  final payloads = <Map<String, Object?>?>[];
  @override
  FirebaseAnalyticsPlatform delegateFor({
    required FirebaseApp app,
    Map<String, dynamic>? webOptions,
  }) => this;
  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async {
    events.add(name);
    payloads.add(parameters);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });
  for (final android in [true, false]) {
    testWidgets(
      'default editor picker cancel then ordered bytes, Android=$android',
      (tester) async {
        final web = _Platform();
        WebViewPlatform.instance = web;
        if (android) {
          FilePickerAndroid.registerWith();
        } else {
          FilePickerDarwin.registerWith();
        }
        final channel = android
            ? FilePickerAndroid().methodChannel
            : FilePickerDarwin().methodChannel;
        final messenger = tester.binding.defaultBinaryMessenger;
        final requests = <String>[];
        final dir = Directory.systemTemp.createTempSync('pub-picker-');
        final first = File('${dir.path}/a.JPEG')..writeAsBytesSync([1, 2]);
        final last = File('${dir.path}/z.png')..writeAsBytesSync([255]);
        addTearDown(() {
          messenger.setMockMethodCallHandler(channel, null);
          dir.deleteSync(recursive: true);
        });
        messenger.setMockMethodCallHandler(channel, (call) async {
          requests.add(call.method);
          if (requests.length == 1) return null;
          return [
            for (final file in [last, first])
              {
                'path': file.path,
                'name': file.uri.pathSegments.last,
                'size': file.lengthSync(),
              },
          ];
        });
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: NotificationEditor(dark: false, onReady: () {}),
            ),
          ),
        );
        web.delegate.finished(editorOrigin);
        await tester.pumpAndSettle();
        final pick =
            tester
                    .widget<TextButton>(find.widgetWithText(TextButton, '이미지'))
                    .onPressed!
                as Future<void> Function();
        final inserts = web.controller.scripts.where(
          (s) => s.contains('superoEditor.insert('),
        );
        await tester.runAsync(pick);
        await tester.pump();
        expect(requests, ['image']);
        expect(inserts, isEmpty);
        expect(find.text('이미지를 불러올 수 없습니다.'), findsNothing);
        await tester.runAsync(pick);
        await tester.pump();
        expect(requests, ['image', 'image']);
        expect(inserts, hasLength(1));
        expect(inserts.single, contains('data:image/png;base64,/w=='));
        expect(inserts.single, contains('data:image/jpeg;base64,AQI='));
        expect(
          inserts.single.indexOf('png'),
          lessThan(inserts.single.indexOf('jpeg')),
        );
      },
    );
  }

  test(
    'Apple provider marker survives refused sign-out until successful retry',
    () async {
      final auth = _Auth();
      FirebaseAuthPlatform.instance = auth;
      const key = '_supero_login_provider';
      FlutterSecureStorage.setMockInitialValues({
        key: 'apple',
        'sdb_theme': 'dark',
      });
      await expectLater(ProviderSessions.clear(), throwsStateError);
      expect(await appStorage.read(key: key), 'apple');
      await ProviderSessions.clear();
      await ProviderSessions.clear();
      expect(auth.attempts, 2);
      expect(await appStorage.read(key: key), isNull);
      expect(await appStorage.read(key: 'sdb_theme'), 'dark');
    },
  );

  test(
    'workout analytics service preserves name and optional payload',
    () async {
      final analytics = _Analytics();
      FirebaseAnalyticsPlatform.instance = analytics;
      await FirebaseAnalyticsService.logCustomEvent('Workout Start');
      await FirebaseAnalyticsService.logCustomEvent('exercise', {'sets': 2});
      expect(analytics.events, ['Workout Start', 'exercise']);
      expect(analytics.payloads, [
        null,
        {'sets': 2},
      ]);
    },
  );

  test('alert multiply asset decodes at its declared dimensions', () async {
    final info = await vg.loadPicture(
      const SvgAssetLoader('assets/svg/multiply.svg'),
      null,
    );
    addTearDown(info.picture.dispose);
    expect(info.size, const Size(22, 29));
  });
}
