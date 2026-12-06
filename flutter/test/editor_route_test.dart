import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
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

void main() {
  testWidgets(
    'only local editor readiness and native gestures reach the picker, and late results are discarded',
    (tester) async {
      final platform = _Platform();
      final previous = WebViewPlatform.instance;
      WebViewPlatform.instance = platform;
      if (previous != null)
        addTearDown(() => WebViewPlatform.instance = previous);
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
}
