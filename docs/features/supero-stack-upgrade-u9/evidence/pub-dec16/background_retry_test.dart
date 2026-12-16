import 'dart:async';
import 'dart:ui' show PluginUtilities;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_messaging_platform_interface/firebase_messaging_platform_interface.dart';
import 'package:firebase_messaging_platform_interface/src/method_channel/method_channel_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

@pragma('vm:entry-point')
Future<void> _receive(RemoteMessage _) async {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  test('failed background isolate registration propagates to both callers and permits one retry', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannelFirebaseMessaging.channel;
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
    });
    final client = MethodChannelFirebaseMessaging(
      app: await Firebase.initializeApp(),
    );
    final unblock = Completer<void>();
    final requests = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (request) async {
      requests.add(request);
      if (requests.length == 1) {
        await unblock.future;
        throw PlatformException(code: 'refused');
      }
      return <String, dynamic>{};
    });
    Future<String> register() async {
      try {
        await client.registerBackgroundMessageHandler(_receive);
        return 'accepted';
      } on PlatformException catch (e) {
        return e.code;
      }
    }

    final before = [register(), register()];
    await pumpEventQueue();
    expect(requests, hasLength(1));
    unblock.complete();
    final responses = await Future.wait(before);
    responses.add(await register());
    responses.add(await register());
    print(
      'registration observations $responses, native calls ${requests.length}',
    );
    expect(responses, ['refused', 'refused', 'accepted', 'accepted']);
    expect(requests, hasLength(2));
    for (final call in requests) {
      expect(call.method, 'Messaging#startBackgroundIsolate');
      expect(
        call.arguments['userCallbackHandle'],
        PluginUtilities.getCallbackHandle(_receive)!.toRawHandle(),
      );
      expect(call.arguments['pluginCallbackHandle'], isA<int>());
    }
    expect(requests.first.arguments, requests.last.arguments);
  });
}
