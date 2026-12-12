import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:path_provider_platform_interface/src/method_channel_path_provider.dart';
import 'package:platform/platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  for (final os in ['android', 'ios']) {
    test('storage paths and missing-directory contract on $os', () async {
      final old = PathProviderPlatform.instance;
      final platform = MethodChannelPathProvider()
        ..setMockPathProviderPlatform(FakePlatform(operatingSystem: os));
      PathProviderPlatform.instance = platform;
      addTearDown(() {
        PathProviderPlatform.instance = old;
        messenger.setMockMethodCallHandler(channel, null);
      });
      final calls = <String>[];
      var missing = false;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return missing ? null : '/synthetic/$os/${call.method}';
      });
      final applicationPath = os == 'android' ? getExternalStorageDirectory : getApplicationDocumentsDirectory;
      final expected = os == 'android' ? 'getStorageDirectory' : 'getApplicationDocumentsDirectory';
      expect((await applicationPath())?.path, '/synthetic/$os/$expected');
      expect((await getTemporaryDirectory()).path, '/synthetic/$os/getTemporaryDirectory');
      missing = true;
      if (os == 'android') {
        expect(await applicationPath(), isNull);
      } else {
        await expectLater(applicationPath(), throwsA(isA<MissingPlatformDirectoryException>()));
      }
      await expectLater(getTemporaryDirectory(), throwsA(isA<MissingPlatformDirectoryException>()));
      expect(calls, [expected, 'getTemporaryDirectory', expected, 'getTemporaryDirectory']);
    });
  }
}
