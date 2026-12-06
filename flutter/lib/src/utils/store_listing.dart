import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const _channel = MethodChannel('com.tk_lck.supero/store');

class StoreListing {
  const StoreListing({required this.openPlayStore, required this.openUrl});

  final Future<bool> Function() openPlayStore;
  final Future<bool> Function(Uri) openUrl;

  static final platform = StoreListing(
    openPlayStore: () async =>
        await _channel.invokeMethod<bool>('openPlayStore') == true,
    openUrl: (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
  );

  Future<bool> open(TargetPlatform target) async {
    if (target == TargetPlatform.iOS) {
      // This is the write-review URL used by in_app_review. Await acceptance
      // from the OS so a failed handoff leaves the update dialog available.
      return openUrl(
        Uri.https('apps.apple.com', '/app/id6444859542', {
          'action': 'write-review',
        }),
      );
    }
    if (target != TargetPlatform.android) return false;
    if (await openPlayStore()) return true;
    const query = {'id': 'com.tk_lck.supero'};
    try {
      if (await openUrl(
        Uri(scheme: 'market', host: 'details', queryParameters: query),
      ))
        return true;
    } on PlatformException {
      // Some Android URL handlers throw when no market activity is installed.
    }
    return openUrl(Uri.https('play.google.com', '/store/apps/details', query));
  }
}
