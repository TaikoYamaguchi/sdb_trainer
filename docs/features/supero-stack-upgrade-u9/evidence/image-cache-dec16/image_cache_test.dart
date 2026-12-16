import 'package:cached_network_image/cached_network_image.dart';
import 'package:file/memory.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as png;
import 'package:sdb_trainer/src/widgets/notification_images.dart';

const url = 'https://fixture.invalid/post.png';

class RecordingCache extends Fake implements BaseCacheManager {
  final calls = <(String, String?, bool)>[];
  bool refuse = true;

  @override
  Stream<FileResponse> getFileStream(
    String source, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) async* {
    calls.add((source, key, withProgress));
    if (refuse) throw StateError('synthetic refusal');
    final file = MemoryFileSystem().file('/generated.png');
    final image = png.Image(width: 3, height: 2)
      ..setPixelRgb(1, 1, 32, 64, 128);
    file.writeAsBytesSync(png.encodePng(image));
    yield FileInfo(file, FileSource.Cache, DateTime.utc(2099), source);
  }
}

void main() {
  test('provider identity includes url or cache key, scale, size and animation interval', () {
    const plain = CachedNetworkImageProvider(url);
    const keyed = CachedNetworkImageProvider(url, cacheKey: 'owned');
    const alias = CachedNetworkImageProvider(
      'https://fixture.invalid/other',
      cacheKey: 'owned',
    );
    expect(keyed, alias);
    expect(alias.hashCode, keyed.hashCode);
    expect(plain, isNot(keyed));
    expect(
      plain,
      isNot(const CachedNetworkImageProvider('https://fixture.invalid/other')),
    );
    expect(plain, isNot(const CachedNetworkImageProvider(url, scale: 2)));
    expect(plain, isNot(const CachedNetworkImageProvider(url, maxHeight: 2)));
    expect(plain, isNot(const CachedNetworkImageProvider(url, maxWidth: 3)));
    expect(
      plain,
      isNot(
        const CachedNetworkImageProvider(
          url,
          minFrameDuration: Duration(milliseconds: 20),
        ),
      ),
    );
  });

  testWidgets(
    'notification renders fallback, evicts failed load and shows cached retry',
    (tester) async {
      final cache = RecordingCache();
      // This test owns its isolate. Reading the lazy default would open platform storage.
      CachedNetworkImageProvider.defaultCacheManager = cache;
      addTearDown(() {
        imageCache.clear();
        imageCache.clearLiveImages();
      });
      const provider = CachedNetworkImageProvider(url);
      const view = Directionality(
        textDirection: TextDirection.ltr,
        child: NotificationContent('<img src="0" alt="offline"/>', [url]),
      );
      await tester.pumpWidget(view);
      await tester.pumpAndSettle();
      expect(find.text('offline'), findsOneWidget);
      expect(cache.calls, [(url, null, true)]);
      expect(imageCache.containsKey(provider), isFalse);
      await tester.pumpWidget(const SizedBox());
      cache.refuse = false;
      final context = tester.element(find.byType(SizedBox).first);
      Object? error;
      await tester.runAsync(
        () => precacheImage(provider, context, onError: (e, _) => error = e),
      );
      expect(error, isNull);
      await tester.pumpWidget(view);
      await tester.pumpAndSettle();
      expect(find.text('offline'), findsNothing);
      final decoded = tester.widget<RawImage>(find.byType(RawImage)).image!;
      expect((decoded.width, decoded.height), (3, 2));
      expect(cache.calls, [(url, null, true), (url, null, true)]);
      expect(imageCache.containsKey(provider), isTrue);
      await tester.pumpWidget(const SizedBox());
      expect(await provider.evict(), isTrue);
      expect(imageCache.containsKey(provider), isFalse);
      const named = CachedNetworkImageProvider(url, cacheKey: 'owned');
      const alias = CachedNetworkImageProvider(
        'https://fixture.invalid/b',
        cacheKey: 'owned',
      );
      final empty = tester.element(find.byType(SizedBox).first);
      for (final p in [named, alias]) {
        await tester.runAsync(
          () => precacheImage(p, empty, onError: (e, _) => error = e),
        );
        expect(error, isNull);
      }
      expect(cache.calls.length, 3);
      expect(cache.calls.last, (url, 'owned', true));
      await tester.pump();
    },
  );
}
