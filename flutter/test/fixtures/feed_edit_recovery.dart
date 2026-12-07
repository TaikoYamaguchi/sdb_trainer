import 'dart:async';
import 'dart:io';

import 'package:image_picker/image_picker.dart' show XFile;

import 'package:sdb_trainer/src/utils/account_session.dart';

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

import '../feed_text_edit_test.dart' show FixtureUsers;
import 'synthetic_profile.dart';

void checkFeedEdit(String mode) {
  testWidgets('lost feed reply: $mode', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const secure = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      secure,
      (call) async => call.method == 'read'
          ? email
          : {
              'state': 'active',
              'generation': 1,
              'email': email,
              'token': 'test-only',
            },
    );
    final history = HistorydataProvider();
    final users = FixtureUsers()..setUserdata(User.fromJson(userJson));
    const images = [
      'http://127.0.0.1/fixture.jpg',
      'http://127.0.0.1/second.jpg',
    ];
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
      'comment': mode == 'text' ? 'earlier' : 'edited',
      'id': mode == 'wrong-id' ? 8 : 7,
      'user_email': mode == 'wrong-owner' ? 'other@fixture.invalid' : email,
      'image': mode == 'missing-image'
          ? [images.first]
          : (mode == 'order' ? images.reversed.toList() : images),
    };
    final selection = TempImgStorage();
    String? localPath;
    if (mode == 'append') {
      final dir = Directory.systemTemp.createTempSync('feed-append-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final local = File('${dir.path}/pending.png')
        ..writeAsBytesSync(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aN1kAAAAASUVORK5CYII=',
          ),
        );
      localPath = local.path;
      selection.setimg([XFile(local.path)]);
    }
    final calls = <String>[];
    final held = Completer<void>();
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<UserdataProvider>.value(value: users),
              ChangeNotifierProvider<HistorydataProvider>.value(value: history),
              ChangeNotifierProvider(create: (_) => PopProvider()),
              ChangeNotifierProvider<TempImgStorage>.value(value: selection),
            ],
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FeedEdit(sdbdata: entry),
                      ),
                    ),
                    child: const Text('open editor'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.text('open editor'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).first, 'edited');
        final submit = find.byType(FloatingActionButton);
        await tester.tap(submit);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        if (mode == 'disposed' || mode == 'replaced') {
          if (mode == 'disposed') {
            Navigator.of(tester.element(find.byType(FeedEdit))).pop();
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 350));
          } else {
            await AccountSessions.platform.begin();
          }
          held.complete();
        }
        await tester.pumpAndSettle();
        final mutations = calls
            .where((call) => call.startsWith('PATCH'))
            .toList();
        expect(mutations, ['PATCH /api/history/comment/edit']);
        expect(calls.contains('GET /api/history/$email'), isTrue);
        if (mode == 'match') {
          expect(find.byType(FeedEdit), findsNothing);
          expect(find.text('open editor'), findsOneWidget);
          expect(history.historydataAll.sdbdatas.single.comment, 'edited');
        } else if (mode == 'disposed' || mode == 'replaced') {
          expect(find.byType(SnackBar), findsNothing);
          expect(history.historydataAll, isNull);
          expect(
            find.byType(FeedEdit),
            mode == 'disposed' ? findsNothing : findsOneWidget,
          );
        } else {
          final mismatch = ['text', 'order', 'missing-image'].contains(mode);
          expect(
            find.text(
              mismatch
                  ? '저장된 내용이 작성한 내용과 다릅니다. 피드를 확인해주세요.'
                  : '저장 결과를 확인할 수 없습니다. 피드를 확인해주세요.',
            ),
            findsOneWidget,
          );
          expect(find.byType(FeedEdit), findsOneWidget);
          final before = List<String>.of(calls);
          await tester.tap(submit);
          await tester.pump();
          expect(calls, before);
          if (localPath != null) {
            expect(selection.images.single.path, localPath);
          }
        }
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
        if (req.method == 'GET' && req.url.path == '/api/history/$email') {
          if (mode == 'lookup-error') return http.Response('', 503);
          if (mode == 'disposed' || mode == 'replaced') await held.future;
          return http.Response(jsonEncode([committed]), 200);
        }
        if (req.method == 'GET' && req.url.path == '/api/history') {
          return http.Response(jsonEncode([committed]), 200);
        }
        throw StateError('unexpected fixture request');
      }),
    );
  });
}
