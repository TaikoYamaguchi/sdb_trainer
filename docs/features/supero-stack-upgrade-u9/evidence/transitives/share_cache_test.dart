import 'package:sqflite_common/src/factory.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/feedCard.dart';
import 'package:share_plus/share_plus.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart'
    show SharePlatform;
import 'package:sqflite/sqflite.dart';

import 'feed_text_edit_test.dart' show FixtureUsers;
import 'fixtures/synthetic_profile.dart';

class Paths extends PathProviderPlatform {
  Paths(this.dir);
  final String dir;
  @override
  Future<String> getTemporaryPath() async => dir;
  @override
  Future<String> getApplicationSupportPath() async => dir;
}

// Only metadata is synthetic here. The separate Android probe runs real SQLite.
class Store implements SqfliteDatabaseFactory, Database {
  Store(this.dir);
  final String dir;
  final opened = Completer<void>();
  final release = Completer<void>();
  int reads = 0;
  @override
  Future<Database> openDatabase(
    String path, {
    OpenDatabaseOptions? options,
  }) async => this;
  @override
  Future<String> getDatabasesPath() async => dir;
  @override
  dynamic noSuchMethod(Invocation call) {
    if (call.memberName == #update) return Future<int>.value(1);
    if (call.memberName != #query) return super.noSuchMethod(call);
    final url = (call.namedArguments[#whereArgs] as List).single as String;
    final name = url.split('/').last;
    if (reads++ == 0) opened.complete();
    return release.future.then<List<Map<String, Object?>>>(
      (_) => [
        {
          '_id': reads,
          'url': url,
          'key': url,
          'relativePath': name,
          'validTill': DateTime.utc(2035).millisecondsSinceEpoch,
          'touched': 1,
          'length': 3,
        },
      ],
    );
  }
}

class Receiver extends SharePlatform {
  final payloads = <ShareParams>[];
  @override
  Future<ShareResult> share(ShareParams params) async {
    payloads.add(params);
    return const ShareResult('fixture', ShareResultStatus.success);
  }
}

void main() {
  const scenario = String.fromEnvironment('SCENARIO');
  testWidgets('photo share from two cached files / $scenario', (tester) async {
    expect(scenario, isIn(['current', 'session', 'disposed']));
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('feed-cache-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final fileDir = Directory(dir.path + '/libCachedImageData')..createSync();
    final names = ['first.png', 'second.png'];
    for (final (i, n) in names.indexed) {
      File(fileDir.path + '/' + n).writeAsBytesSync([i, 127, 255]);
    }
    final store = (await tester.runAsync(() async => Store(dir.path)))!;
    databaseFactory = store;
    PathProviderPlatform.instance = Paths(dir.path);
    final receiver = Receiver();
    SharePlatform.instance = receiver;
    final entry = SDBdata.fromJson({
      'id': 7,
      'user_email': email,
      'exercises': [],
      'date': '2026-12-07',
      'new_record': 0,
      'workout_time': 12,
      'like': [],
      'image': <String>[],
      'comment': 'existing',
      'nickname': 'fixture',
      'comment_length': 0,
      'isVisible': true,
    });
    final users = FixtureUsers()..setUserdata(User.fromJson(userJson));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UserdataProvider>.value(value: users),
          ChangeNotifierProvider(create: (_) => HistorydataProvider()),
          ChangeNotifierProvider(create: (_) => PopProvider()),
          ChangeNotifierProvider(create: (_) => TempImgStorage()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FeedCard(
                sdbdata: entry,
                index: 0,
                feedListCtrl: 1,
                openUserDetail: false,
                ad: false,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    final item = tester.widget<PopupMenuItem>(
      find.ancestor(
        of: find.text('사진공유'),
        matching: find.byType(PopupMenuItem<dynamic>),
      ),
    );
    entry.image = names.map((n) => 'https://cache.invalid/' + n).toList();
    late Future<void> share;
    await tester.runAsync(() async {
      share = Function.apply(item.onTap!, []) as Future<void>;
      await store.opened.future.timeout(const Duration(seconds: 5));
      item.onTap!();
      if (scenario == 'session') {
        final sessions = AccountSessions.platform;
        sessions.cancel((epoch: sessions.epoch, generation: 1));
      }
    });
    if (scenario == 'disposed')
      await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      store.release.complete();
      await share.timeout(const Duration(seconds: 5));
      expect(store.reads, 2);
      if (scenario == 'current') {
        final files = receiver.payloads.single.files!;
        expect(files.map((f) => f.name), names);
        for (final (i, file) in files.indexed) {
          expect(await file.readAsBytes(), [i, 127, 255]);
        }
      } else {
        expect(receiver.payloads, isEmpty);
      }
    });
  });
}
