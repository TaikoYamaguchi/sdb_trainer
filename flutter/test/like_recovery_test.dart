import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';

const email = 'athlete@example.invalid';
Map<String, dynamic> record(int id, List<String> likes) => {
  'id': id,
  'user_email': email,
  'exercises': [],
  'date': '2026-12-07',
  'new_record': 0,
  'workout_time': 12,
  'like': likes,
  'image': [],
  'comment': '',
  'nickname': 'fixture',
  'comment_length': 0,
  'isVisible': true,
};
void main() {
  test(
    'a lost response for a paginated history recovers via the author history',
    () async {
      final provider = HistorydataProvider();
      final entry = SDBdata.fromJson(record(3, []));
      final calls = <String>[];
      await http.runWithClient(
        () async {
          await expectLater(
            provider.setHistoryLiked(entry, email, true),
            throwsStateError,
          );
          expect(calls, ['PATCH']);
          expect(await provider.setHistoryLiked(entry, email, true), true);
          expect(calls, ['PATCH', 'GET']);
        },
        () => MockClient((r) async {
          expect(r.url.host, '127.0.0.1');
          calls.add(r.method);
          if (r.method == 'PATCH') return http.Response('{}', 500);
          if (r.url.path == '/api/history/$email') {
            return http.Response(
              jsonEncode([
                record(3, [email]),
              ]),
              200,
            );
          }
          return http.Response(
            jsonEncode([for (var id = 75; id > 55; id--) record(id, [])]),
            200,
          );
        }),
      );
      provider.dispose();
    },
  );
  test('a read preceding completion of an uncertain older write retains uncertainty without another append', () async {
    final provider = HistorydataProvider();
    final entry = SDBdata.fromJson(record(3, []));
    final likes = <String>[];
    var writes = 0;
    await http.runWithClient(
      () async {
        await expectLater(
          provider.setHistoryLiked(entry, email, true),
          throwsStateError,
        );
        expect(await provider.setHistoryLiked(entry, email, true), false);
        likes.add(
          email,
        ); // Previously unconfirmed server operation finishes after the read.
        expect(await provider.setHistoryLiked(entry, email, true), true);
        expect(writes, 1);
        expect(likes, [email]);
      },
      () => MockClient((r) async {
        expect(r.url.host, '127.0.0.1');
        if (r.method == 'GET') {
          return http.Response(jsonEncode([record(3, List.of(likes))]), 200);
        }
        writes++;
        if (writes == 1) return http.Response('{}', 503);
        likes.add(email);
        return http.Response(jsonEncode(record(3, likes)), 200);
      }),
    );
    provider.dispose();
  });
}
