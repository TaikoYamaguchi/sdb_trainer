import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/feed/feedEdit.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/utils/feedCard.dart';

import 'feed_text_edit_test.dart' show FixtureUsers;
import 'fixtures/synthetic_profile.dart';

class FixtureProxy extends HttpOverrides {
  FixtureProxy(this.port);
  final int port;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = (uri) {
      if (uri.host != '127.0.0.1' || uri.port != 19127) {
        throw StateError('Outside synthetic projection');
      }
      return 'PROXY 127.0.0.1:$port';
    };
    return client;
  }
}

void main() {
  testWidgets(
    'lost reply after a received multipart append holds the selection and prevents another send',
    (tester) async {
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
        'image': <String>[],
        'comment': 'previous',
        'nickname': 'fixture',
        'comment_length': 0,
        'isVisible': true,
      });
      final dir = Directory.systemTemp.createTempSync('u9-lost-append-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aN1kAAAAASUVORK5CYII=',
      );
      final image = File('${dir.path}/pending.png')..writeAsBytesSync(bytes);
      final selection = TempImgStorage()..setimg([XFile(image.path)]);
      final users = FixtureUsers()..setUserdata(User.fromJson(userJson));
      final methods = <String>[];
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UserdataProvider>.value(value: users),
            ChangeNotifierProvider(create: (_) => HistorydataProvider()),
            ChangeNotifierProvider(create: (_) => PopProvider()),
            ChangeNotifierProvider<TempImgStorage>.value(value: selection),
          ],
          child: MaterialApp(home: FeedEdit(sdbdata: entry)),
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextFormField).first, 'edited');
      final card = tester.state<FeedCardState>(find.byType(FeedCard));
      await tester.runAsync(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        final receipt = <List<int>>[];
        try {
          server.listen((req) async {
            methods.add('${req.method} ${req.uri.path}');
            expect(req.uri.path, '/api/temp/historyimages/7');
            expect(
              req.headers.value(HttpHeaders.authorizationHeader),
              'Bearer fixture-only',
            );
            final body = await req.fold<List<int>>(
              [],
              (out, data) => out..addAll(data),
            );
            expect(latin1.decode(body), contains('filename="pending.png"'));
            expect(latin1.decode(body), contains(latin1.decode(bytes)));
            receipt.add(body);
            final socket = await req.response.detachSocket(writeHeaders: false);
            socket.destroy();
          });
          await HttpOverrides.runWithHttpOverrides(
            () => http.runWithClient(
              () async {
                await card.submitExChange().timeout(
                  const Duration(seconds: 10),
                );
                await card.submitExChange();
              },
              () => MockClient((req) async {
                expect(req.url.host, '127.0.0.1');
                methods.add('${req.method} ${req.url.path}');
                if (req.method == 'PATCH' &&
                    req.url.path == '/api/history/comment/edit') {
                  return http.Response(
                    jsonEncode({'id': 7, 'comment': 'edited'}),
                    200,
                  );
                }
                expect(req.method, 'GET');
                expect(req.url.path, '/api/history/$email');
                expect(receipt, hasLength(1));
                return http.Response(
                  jsonEncode([
                    {
                      ...entry.toJson(),
                      'comment': 'edited',
                      'image': ['http://127.0.0.1/server-assigned.png'],
                    },
                  ]),
                  200,
                );
              }),
            ),
            FixtureProxy(server.port),
          );
          expect(receipt, hasLength(1));
        } finally {
          await server.close(force: true);
        }
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(methods, [
        'PATCH /api/history/comment/edit',
        'POST /api/temp/historyimages/7',
        'GET /api/history/$email',
      ]);
      expect(find.text('저장 결과를 확인할 수 없습니다. 피드를 확인해주세요.'), findsOneWidget);
      expect(find.byType(FeedEdit), findsOneWidget);
      expect(selection.images.single.path, image.path);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
