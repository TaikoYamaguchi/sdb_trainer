import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/pages/feed/feedEdit.dart';

import 'fixtures/synthetic_profile.dart';

class FixtureUsers extends UserdataProvider {
  @override
  get userFriendsAll => UserList.fromJson([userJson]);
}

void main() {
  testWidgets(
    'retry after a rejected feed edit sends the corrected draft and preserves attachments',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (c) async => {
          'state': 'active',
          'generation': 1,
          'email': email,
          'token': 'fixture-only',
        },
      );
      final entry = SDBdata.fromJson({
        'id': 7,
        'user_email': email,
        'exercises': [],
        'date': '2026-12-07',
        'new_record': 0,
        'workout_time': 12,
        'like': [],
        'image': ['http://127.0.0.1/fixture.jpg'],
        'comment': 'old text',
        'nickname': 'prior',
        'comment_length': 0,
        'isVisible': true,
      });
      final users = FixtureUsers()..setUserdata(User.fromJson(userJson));
      final bodies = <dynamic>[];
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider<UserdataProvider>.value(value: users),
                ChangeNotifierProvider<HistorydataProvider>(
                  create: (_) => HistorydataProvider(),
                ),
                ChangeNotifierProvider<PopProvider>(
                  create: (_) => PopProvider(),
                ),
                ChangeNotifierProvider<TempImgStorage>(
                  create: (_) => TempImgStorage(),
                ),
              ],
              child: MaterialApp(home: FeedEdit(sdbdata: entry)),
            ),
          );
          await tester.pump();
          await tester.enterText(find.byType(TextFormField).first, 'changed');
          tester
              .widget<FloatingActionButton>(find.byType(FloatingActionButton))
              .onPressed!();
          await tester.pump();
          await tester.enterText(find.byType(TextFormField).first, 'corrected');
          tester
              .widget<FloatingActionButton>(find.byType(FloatingActionButton))
              .onPressed!();
          await tester.pump();
          expect(
            [for (final body in bodies) body['comment']],
            ['changed', 'corrected'],
          );
          expect(entry.image, ['http://127.0.0.1/fixture.jpg']);
          await tester.pumpWidget(const SizedBox());
        },
        () => MockClient((r) async {
          if (r.url.host != '127.0.0.1' ||
              r.method != 'PATCH' ||
              r.url.path != '/api/history/comment/edit') {
            throw StateError('Unanticipated request ${r.method} ${r.url.path}');
          }
          bodies.add(jsonDecode(r.body));
          return http.Response('{}', 422);
        }),
      );
    },
  );
}
