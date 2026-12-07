import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/feed/feedEdit.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';

import 'feed_text_edit_test.dart' show FixtureUsers;
import 'fixtures/synthetic_profile.dart';

void main() {
  const serverApplied = bool.fromEnvironment(
    "U9_FEED_APPLIED",
    defaultValue: true,
  );
  testWidgets('lost reply with serverApplied=$serverApplied', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const secure = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      secure,
      (_) async => {
        'state': 'active',
        'generation': 1,
        'email': email,
        'token': 'test-only',
      },
    );
    final history = HistorydataProvider();
    final users = FixtureUsers()..setUserdata(User.fromJson(userJson));
    const images = ['http://127.0.0.1/fixture.jpg'];
    final entry = SDBdata.fromJson({
      'id': 7,
      'user_email': email,
      'exercises': [],
      'date': '2026-12-07',
      'new_record': 0,
      'workout_time': 12,
      'like': [],
      'image': images,
      'comment': 'earlier',
      'nickname': 'fixture',
      'comment_length': 0,
      'isVisible': true,
    });
    final committed = {
      ...entry.toJson(),
      'comment': serverApplied ? 'edited' : 'earlier',
      'image': serverApplied ? images : <String>[],
    };
    final calls = <String>[];
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<UserdataProvider>.value(value: users),
              ChangeNotifierProvider<HistorydataProvider>.value(value: history),
              ChangeNotifierProvider(create: (_) => PopProvider()),
              ChangeNotifierProvider(create: (_) => TempImgStorage()),
            ],
            child: MaterialApp(home: FeedEdit(sdbdata: entry)),
          ),
        );
        await tester.pump();
        await tester.enterText(find.byType(TextFormField).first, 'edited');
        final submit = find.byType(FloatingActionButton);
        await tester.tap(submit);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        for (var n = 0; n < 20 && history.historydataAll == null; n++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(calls, ['PATCH /api/history/comment/edit', 'GET /api/history']);
        expect(history.historydataAll, isNotNull);
        final fromServer = history.historydataAll.sdbdatas.single;
        expect(fromServer.id, 7);
        expect(fromServer.comment, committed['comment']);
        expect(fromServer.image, committed['image']);
        const inspection = '저장 결과를 확인할 수 없습니다. 피드를 확인해주세요.';
        final message = find.text(inspection);
        expect(message, findsOneWidget);
        expect(find.byType(FeedEdit), findsOneWidget);
        await tester.tap(submit);
        await tester.pump();
        expect(calls, ['PATCH /api/history/comment/edit', 'GET /api/history']);
        print(
          'U9_FEED ' +
              jsonEncode({
                'serverApplied': serverApplied,
                'returnedText': fromServer.comment,
                'returnedAttachments': fromServer.image,
                'requests': calls,
                'editorVisible': true,
                'resultMessage': inspection,
                'draftText': 'edited',
                'draftAttachments': images,
              }),
        );
        await tester.pumpWidget(const SizedBox());
      },
      () => MockClient((req) async {
        expect(req.url.host, '127.0.0.1');
        calls.add('${req.method} ${req.url.path}');
        if (req.method == 'PATCH' &&
            req.url.path == '/api/history/comment/edit') {
          expect(jsonDecode(req.body)['comment'], 'edited');
          throw http.ClientException('synthetic lost response');
        }
        if (req.method == 'GET' && req.url.path == '/api/history') {
          return http.Response(jsonEncode([committed]), 200);
        }
        throw StateError('unexpected fixture request');
      }),
    );
  });
}
