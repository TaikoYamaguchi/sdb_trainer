import 'package:sdb_trainer/src/model/notification.dart' as model;
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart';
import 'package:sdb_trainer/providers/notification.dart';
import 'package:sdb_trainer/src/model/notification_draft.dart';
import 'package:sdb_trainer/src/widgets/notification_images.dart';

void main() {
  const linked = 'https://images.invalid/picture';
  final draft = NotificationDraft.fromHtml(
    'Synthetic title',
    '<p><img src="data:image/png;base64,AQID"><img src="$linked"><img src="data:image/gif;base64,BAUG"></p><table><tr><td>사과</td></tr></table><video controls src="https://video.invalid/7"></video>',
  );

  test(
    'create and retry a failed ordered multipart upload on loopback',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final paths = <String>[];
      final uploads = <String>[];
      final authorizations = <String?>[];
      final types = <String?>[];
      Map<String, dynamic>? created;
      server.listen((request) async {
        paths.add('${request.method} ${request.uri.path}');
        request.response.headers.contentType = ContentType.json;
        if (request.uri.path == '/api/notificationcreate') {
          created = jsonDecode(
            await utf8.decodeStream(request),
          ) as Map<String, dynamic>;
          request.response.write('{"id":42}');
        } else {
          final body = await request.fold<List<int>>(
            [],
            (bytes, chunk) => bytes..addAll(chunk),
          );
          uploads.add(latin1.decode(body));
          authorizations.add(
            request.headers.value(HttpHeaders.authorizationHeader),
          );
          types.add(request.headers.value(HttpHeaders.contentTypeHeader));
          if (uploads.length == 1) {
            request.response.statusCode = 422;
            request.response.write('{}');
          } else {
            request.response.write(
              jsonEncode({
                ...created!,
                'id': 42,
                'images': [
                  'https://uploads.invalid/0',
                  'https://uploads.invalid/1',
                ],
              }),
            );
          }
        }
        await request.response.close();
      });
      final submission = NotificationdataProvider(
        baseUrl: 'http://127.0.0.1:${server.port}',
        readToken: () async => 'synthetic-7',
      ).beginSubmission();
      await expectLater(submission.submit(draft), throwsA(anything));
      expect(submission.createdId, 42);
      expect(submission.complete, isFalse);
      await Future.wait([submission.submit(draft), submission.submit(draft)]);
      expect(submission.complete, isTrue);
      expect(paths, [
        'POST /api/notificationcreate',
        'POST /api/temp/notificationimages/42',
        'POST /api/temp/notificationimages/42',
      ]);
      expect(created!['title'], 'Synthetic title');
      expect(created!['ispopup'], isTrue);
      expect(created!['images'], isEmpty);
      final html = parse(created!['content']['html'] as String);
      expect(html.querySelectorAll('img').map((e) => e.attributes['src']), [
        '0',
        linked,
        '1',
      ]);
      expect(html.querySelector('td')!.text, '사과');
      expect(
        html.querySelector('video')!.attributes['src'],
        'https://video.invalid/7',
      );
      for (final body in uploads) {
        expect(RegExp('name="files"').allMatches(body), hasLength(2));
        expect(
          body.indexOf('image-0.png'),
          lessThan(body.indexOf('image-1.gif')),
        );
        expect(body, contains(String.fromCharCodes([1, 2, 3])));
        expect(body, contains(String.fromCharCodes([4, 5, 6])));
      }
      expect(authorizations, everyElement('Bearer synthetic-7'));
      expect(types, everyElement(startsWith('multipart/form-data')));
    },
  );

  test('a lost create acknowledgement holds the same draft without a second POST', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var creates = 0;
    server.listen((request) async {
      await request.drain<void>();
      creates++;
      // This receiver has consumed the write. It cannot return a usable record ID.
      request.response.write('{');
      await request.response.close();
    });
    final submission = NotificationdataProvider(
      baseUrl: 'http://127.0.0.1:${server.port}', readToken: () async => 'synthetic-7',
    ).beginSubmission();
    await expectLater(submission.submit(draft), throwsA(isA<UnconfirmedNoticeWrite>()));
    expect(submission.needsInspection, isTrue);
    await expectLater(submission.submit(draft), throwsA(isA<UnconfirmedNoticeWrite>()));
    expect(creates, 1);
    expect(submission.complete, isFalse);
  });

  test('an uncertain uploaded image requires inspection without replay', () async {
    var calls = 0;
    final submission = NotificationSubmission(create: (_) async => 42, upload: (_, _) async {
      calls++;
      throw const UnconfirmedNoticeWrite();
    });
    await expectLater(submission.submit(draft), throwsA(isA<UnconfirmedNoticeWrite>()));
    await expectLater(submission.submit(draft), throwsA(isA<UnconfirmedNoticeWrite>()));
    expect(submission.createdId, 42);
    expect(submission.needsInspection, isTrue);
    expect(calls, 1);
  });

  test('inspection of opaque server URLs preserves the held upload and original order', () async {
    var creates = 0;
    var uploads = 0;
    final session = NotificationSubmission(create: (_) async { creates++; return 47; },
      upload: (_, _) async { uploads++; throw const UnconfirmedNoticeWrite(); });
    await expectLater(session.submit(draft), throwsA(isA<UnconfirmedNoticeWrite>()));
    for (final images in [<String>[], ['a'], ['a','a'], ['b','a'], ['unrelated1','unrelated2']]) {
      final record = model.Notification(id: 47, title: draft.notification.title,
          content: draft.notification.content, images: images, ispopup: true);
      expect(session.inspect(model.NotificationList(notifications: [record])), same(record));
      expect(session.needsInspection, isTrue);
      expect(session.complete, isFalse);
      await expectLater(session.submit(draft), throwsA(isA<UnconfirmedNoticeWrite>()));
    }
    expect(session.inspect(model.NotificationList(notifications: [])), isNull);
    expect([creates, uploads], [1, 1]);
  });

  test('missing or refused create never attempts an upload', () async {
    for (final create in [
      () async => 0,
      () async => throw StateError('refused'),
    ]) {
      var uploads = 0;
      final session = NotificationSubmission(
        create: (_) => create(),
        upload: (_, _) async {
          uploads++;
        },
      );
      await expectLater(session.submit(draft), throwsA(anything));
      expect(uploads, 0);
      expect(session.createdId, isNull);
    }
  });

  test(
    'editor with no chosen image creates once and performs no upload',
    () async {
      var creates = 0;
      final submission = NotificationSubmission(
        create: (_) async => ++creates,
        upload: (_, _) async => fail('Unexpected upload'),
      );
      final empty = NotificationDraft.fromHtml('Text only', '<p>Only text</p>');
      await submission.submit(empty);
      await submission.submit(empty);
      expect(creates, 1);
    },
  );

  test('reopened details resolve indexed and linked media and tolerate missing images', () {
    expect(notificationImageUrl('0', [linked]), linked);
    expect(notificationImageUrl(linked, null), linked);
    expect(notificationImageUrl('1', [linked]), isNull);
    expect(notificationImageUrl(null, []), isNull);
    expect(notificationImageUrl('javascript:invalid', null), isNull);
    expect(
      () => NotificationDraft.fromHtml(
        'Invalid',
        '<img src="data:text/plain;base64,QQ==">',
      ),
      throwsFormatException,
    );
  });
}
