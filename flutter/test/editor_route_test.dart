import 'dart:convert';
import 'dart:io';
import 'package:http/io_client.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/providers/notification.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/pages/profile/htmlEditor_Notification.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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

class _RefusingOs extends UrlLauncherPlatform {
  @override
  Null get linkDelegate => null;
  int calls = 0;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    if (url != 'https://fixture.invalid/visible') {
      throw StateError('unexpected synthetic route');
    }
    calls++;
    throw PlatformException(code: 'ACTIVITY_UNAVAILABLE');
  }
}

class _LoopbackSockets extends HttpOverrides {}

class _NoticeClient extends http.BaseClient {
  _NoticeClient(this.port);
  final int port;
  final _io = IOClient(_LoopbackSockets().createHttpClient(null));
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (request.url.host != '127.0.0.1' || request.url.port != port) {
      throw StateError('Unexpected fixture origin');
    }
    return _io.send(request);
  }
  @override
  void close() => _io.close();
}

void main() {
  testWidgets('dropped create response permits list inspection without losing or reposting the editor draft', (tester) async {
    final server = (await tester.runAsync(() => HttpServer.bind(InternetAddress.loopbackIPv4, 0)))!;
    addTearDown(() => server.close(force: true));
    final methods = <String>[];
    final saved = <Map<String, dynamic>>[];
    await tester.runAsync(() async {
    server.listen((request) async {
      methods.add(request.method);
      if (request.method == 'POST') {
        final body = jsonDecode(await utf8.decodeStream(request)) as Map<String, dynamic>;
        saved.add({...body, 'id': 31});
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.destroy();
      } else {
        await request.drain<void>();
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(saved));
        await request.response.close();
      }
    });
    });
    final web = _Platform();
    WebViewPlatform.instance = web;
    tester.view.physicalSize = const Size(1250, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => NotificationdataProvider(baseUrl: 'http://127.0.0.1:${server.port}', readToken: () async => 'fixture')),
      ChangeNotifierProvider(create: (_) => PopProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ], child: MaterialApp(home: NotificationHtmlEditor())));
    await tester.pump();
    web.delegate.finished(editorOrigin);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'fixture notice');
    web.controller.response = '{"value":"<p>retained text</p>"}';
    final submit = find.widgetWithText(TextButton, 'Submit');
    final action = tester.widget<TextButton>(submit).onPressed! as Future<void> Function();
    await tester.runAsync(() => http.runWithClient(() async {
      final first = action();
      await action();
      await first.timeout(const Duration(seconds: 6));
    }, () => _NoticeClient(server.port)));
    await tester.pumpAndSettle();
    expect(methods, ['POST']);
    expect(tester.widget<TextButton>(submit).onPressed, isNull);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed, isNull);
    final inspect = tester.widget<TextButton>(find.widgetWithText(TextButton, '공지 목록 확인')).onPressed!;
    late Future<void> inspected;
    await tester.runAsync(() => http.runWithClient(() async {
      inspected = (inspect as Future<void> Function())();

    }, () => _NoticeClient(server.port)));
    for (var i = 0; find.byType(ExpansionTile).evaluate().isEmpty && i < 150; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(methods, ['POST', 'GET']);
    expect(find.byType(ExpansionTile), findsOneWidget);
    Navigator.pop(tester.element(find.byType(ExpansionTile)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() => inspected.timeout(const Duration(seconds: 4)));
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, 'fixture notice');
    expect(tester.widget<TextButton>(submit).onPressed, isNull);
    expect(methods, ['POST', 'GET']);
    await tester.pumpWidget(const SizedBox());
  });

  for (final status in [200, 503]) {
    testWidgets('editor holds a second submission after an uncertain HTTP $status response', (tester) async {
      final platform = _Platform();
      WebViewPlatform.instance = platform;
      tester.view.physicalSize = const Size(1250, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var writes = 0;
      await http.runWithClient(() async {
        await tester.pumpWidget(MultiProvider(providers: [
          ChangeNotifierProvider(create: (_) => NotificationdataProvider(baseUrl: 'http://127.0.0.1:19127', readToken: () async => 'synthetic')),
          ChangeNotifierProvider(create: (_) => PopProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ], child: MaterialApp(home: NotificationHtmlEditor())));
        await tester.pump();
        platform.delegate.finished(editorOrigin);
        await tester.pumpAndSettle();
        platform.controller.response = '{"value":"<p>Fixture</p>"}';
        final submit = find.widgetWithText(TextButton, 'Submit');
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pump();
        await tester.pump();
        await tester.tap(submit);
        await tester.pump();
        expect(writes, 1);
        expect(tester.widget<TextButton>(submit).onPressed, isNull);
        expect(find.text('공지 목록 확인'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }, () => MockClient((request) async {
        expect(request.url.host, '127.0.0.1');
        expect(request.url.path, '/api/notificationcreate');
        writes++;
        return http.Response.bytes([255], status);
      }));
    });
  }

  testWidgets(
    'only local editor readiness and native gestures reach the picker, and late results are discarded',
    (tester) async {
      final platform = _Platform();
      final previous = WebViewPlatform.instance;
      WebViewPlatform.instance = platform;
      if (previous != null) {
        addTearDown(() => WebViewPlatform.instance = previous);
      }
      final key = GlobalKey<NotificationEditorState>();
      var ready = 0, picks = 0;
      var result = Completer<List<PlatformFile>>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationEditor(
              key: key,
              dark: false,
              onReady: () => ready++,
              pickImages: () {
                picks++;
                return result.future;
              },
            ),
          ),
        ),
      );
      await tester.pump();
      final delegate = platform.delegate;
      expect(
        await delegate.navigate(
          const NavigationRequest(
            url: 'https://external.invalid',
            isMainFrame: true,
          ),
        ),
        NavigationDecision.prevent,
      );
      expect(
        await delegate.navigate(
          const NavigationRequest(url: editorOrigin, isMainFrame: false),
        ),
        NavigationDecision.prevent,
      );
      delegate.finished('https://external.invalid');
      await tester.pump();
      expect(ready, 0);
      expect(picks, 0);
      delegate.finished(editorOrigin);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(ready, 1);
      platform.controller.response = 'malformed';
      await expectLater(key.currentState!.html(), throwsFormatException);
      final button = tester
          .widget<TextButton>(find.widgetWithText(TextButton, '이미지'))
          .onPressed!;
      button();
      await tester.pump();
      expect(picks, 1);
      result.complete([]);
      await tester.pump();
      expect(
        platform.controller.scripts.where(
          (s) => s.contains('superoEditor.insert'),
        ),
        isEmpty,
      );
      result = Completer<List<PlatformFile>>();
      button();
      await tester.pump();
      result.completeError(StateError('picker unavailable'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('이미지를 불러올 수 없습니다.'), findsOneWidget);
      result = Completer<List<PlatformFile>>();
      button();
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      result.complete([]);
      await tester.pump();
      expect(
        platform.controller.scripts.where(
          (s) => s.contains('superoEditor.insert'),
        ),
        isEmpty,
      );
      expect(picks, 3);
    },
  );
  testWidgets(
    'a failed external launch restores the editor selection',
    (tester) async {
      final web = _Platform(), previous = WebViewPlatform.instance;
      WebViewPlatform.instance = web;
      if (previous != null) {
        addTearDown(() => WebViewPlatform.instance = previous);
      }
      final os = _RefusingOs();
      final old = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = os;
      addTearDown(() => UrlLauncherPlatform.instance = old);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NotificationEditor(dark: false, onReady: () {})),
        ),
      );
      await tester.pump();
      web.delegate.finished(editorOrigin);
      await tester.pumpAndSettle();
      web.controller.response = '{"value":"https://fixture.invalid/visible"}';
      final dynamic button = tester
          .widget<TextButton>(find.widgetWithText(TextButton, '링크 열기'))
          .onPressed;
      await button();
      expect(os.calls, 1);
      expect(web.controller.scripts, contains('superoEditor.save()'));
      expect(web.controller.scripts, contains('superoEditor.restore()'));
    },
  );
}
