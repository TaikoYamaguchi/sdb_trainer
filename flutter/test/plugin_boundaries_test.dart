import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sdb_trainer/src/utils/google_account_prompt.dart';
import 'package:sdb_trainer/src/utils/notification.dart';
import 'package:sdb_trainer/src/utils/store_listing.dart';

void main() {
  test(
    'Google initialization is shared; each gesture returns its own account',
    () async {
      var initializations = 0;
      var prompts = 0;
      final ready = Completer<void>();
      final prompt = GoogleAccountPrompt(
        initialize: () {
          initializations++;
          return ready.future;
        },
        authenticate: () async {
          prompts++;
          return (
            email: 'person$prompts@example.test',
            name: 'Fixture',
            photo: null,
          );
        },
      );
      final first = prompt.select();
      final second = prompt.select();
      expect(prompts, 0);
      ready.complete();
      expect((await first)?.email, 'person1@example.test');
      expect((await second)?.email, 'person2@example.test');
      expect(initializations, 1);
    },
  );

  test('a canceled account prompt leaves the exchange untouched and SDK errors propagate', () async {
    var code = GoogleSignInExceptionCode.canceled;
    final prompt = GoogleAccountPrompt(
      initialize: () async {},
      authenticate: () async => throw GoogleSignInException(code: code),
    );
    var exchanges = 0;
    Future<void> login() async {
      if (await prompt.select() != null) exchanges++;
    }

    await login();
    code = GoogleSignInExceptionCode.clientConfigurationError;
    await expectLater(login(), throwsA(isA<GoogleSignInException>()));
    expect(exchanges, 0);
  });

  test(
    'Google initialization failure permits a fresh initialization on retry',
    () async {
      var attempts = 0;
      final prompt = GoogleAccountPrompt(
        initialize: () async {
          if (++attempts == 1) throw StateError('temporary');
        },
        authenticate: () async =>
            (email: 'person@example.test', name: null, photo: null),
      );
      await expectLater(prompt.select(), throwsStateError);
      expect((await prompt.select())?.email, 'person@example.test');
      expect(attempts, 2);
    },
  );

  test('only a successful native notification registration allows startup to continue', () async {
    var ready = 0;
    Future<void> start(Future<bool?> Function() initialize) async {
      await initLocalNotificationPlugin(
        initialize: (settings) {
          expect(settings.android?.defaultIcon, 'launch_background');
          return initialize();
        },
      );
      ready++;
    }

    for (final response in [false, null]) {
      await expectLater(start(() async => response), throwsStateError);
    }
    await expectLater(
      start(() async => throw StateError('unavailable')),
      throwsStateError,
    );
    expect(ready, 0);
    await start(() async => true);
    expect(ready, 1);
  });

  test('Android tries the official Play Store first, then generic market and HTTPS', () async {
    final calls = <String>[];
    var official = true;
    var market = false;
    var browser = true;
    final listing = StoreListing(
      openPlayStore: () async {
        calls.add('play');
        return official;
      },
      openUrl: (uri) async {
        calls.add(uri.toString());
        return uri.scheme == 'market' ? market : browser;
      },
    );
    expect(await listing.open(TargetPlatform.android), isTrue);
    expect(calls, ['play']);
    calls.clear();
    official = false;
    expect(await listing.open(TargetPlatform.android), isTrue);
    expect(calls, [
      'play',
      'market://details?id=com.tk_lck.supero',
      'https://play.google.com/store/apps/details?id=com.tk_lck.supero',
    ]);
    calls.clear();
    market = true;
    expect(await listing.open(TargetPlatform.android), isTrue);
    expect(calls.length, 2);
    market = browser = false;
    expect(await listing.open(TargetPlatform.android), isFalse);
  });

  test(
    'iOS uses the write-review link and propagates a declined handoff',
    () async {
      Uri? target;
      final listing = StoreListing(
        openPlayStore: () => throw StateError('unexpected'),
        openUrl: (uri) async {
          target = uri;
          return false;
        },
      );
      expect(await listing.open(TargetPlatform.iOS), isFalse);
      expect(
        target.toString(),
        'https://apps.apple.com/app/id6444859542?action=write-review',
      );
    },
  );
}
