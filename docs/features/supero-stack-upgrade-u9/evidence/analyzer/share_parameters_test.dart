import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart'
    show SharePlatform;

class Receiver extends SharePlatform {
  final received = <ShareParams>[];
  @override
  Future<ShareResult> share(ShareParams params) async {
    received.add(params);
    return const ShareResult('fixture', ShareResultStatus.success);
  }
}

void main() {
  test(
    'share API preserves platform payload, origin, order and result',
    () async {
      final receiver = Receiver();
      SharePlatform.instance = receiver;
      final files = [XFile('first.png'), XFile('second.png')];
      const origin = Rect.fromLTWH(3, 5, 20, 30);
      final old = await Share.shareXFiles(files, text: '운동');
      final next = await SharePlus.instance.share(
        ShareParams(files: files, text: '운동'),
      );
      expect(next.status, old.status);
      await Share.share('설치', sharePositionOrigin: origin);
      await SharePlus.instance.share(
        ShareParams(text: '설치', sharePositionOrigin: origin),
      );
      expect(receiver.received.length, 4);
      for (final i in [0, 2]) {
        final a = receiver.received[i];
        final b = receiver.received[i + 1];
        expect(b.text, a.text);
        expect(b.files?.map((f) => f.path), a.files?.map((f) => f.path));
        expect(b.sharePositionOrigin, a.sharePositionOrigin);
        expect(b.downloadFallbackEnabled, a.downloadFallbackEnabled);
      }
    },
  );
}
