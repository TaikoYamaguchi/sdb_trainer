import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/repository/history_repository.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart' show Sets;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'completed workout is recovered by a fresh account history provider',
    () async {
      const owner = 'athlete@example.invalid';
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async {
          expect(call.arguments['key'], 'sdb_email');
          return owner;
        },
      );
      final records = <Map<String, dynamic>>[];
      final requests = <String>[];
      await http.runWithClient(
        () async {
          final saved = await HistoryPost(
            user_email: owner,
            nickname: 'Athlete',
            new_record: 1,
            workout_time: 720,
            exercises: [
              Exercises(
                name: 'Synthetic lift',
                sets: [Sets(index: 0, weight: 25, reps: 8, ischecked: true)],
                onerm: 30,
                goal: 32,
                date: '2026-12-06',
                isCardio: false,
              ),
            ],
          ).postHistory();
          expect(saved['id'], 47);
          for (var launch = 0; launch < 2; launch++) {
            final history = HistorydataProvider();
            await history.getdata();
            final entry = (history.historydata as SDBdataList).sdbdatas.single;
            expect(
              [
                entry.id,
                entry.user_email,
                entry.workout_time,
                entry.new_record,
              ],
              [47, owner, 720, 1],
            );
            final set = entry.exercises.single.sets.single;
            expect([set.weight, set.reps, set.ischecked], [25.0, 8, true]);
            history.dispose();
          }
          expect(requests, ['POST', 'GET', 'GET']);
        },
        () => MockClient((request) async {
          expect(request.url.host, '127.0.0.1');
          requests.add(request.method);
          if (request.method == 'POST') {
            expect(request.url.path, '/api/historycreate');
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            records.add({
              ...body,
              'id': 47,
              'date': '2026-12-06',
              'comment_length': 0,
              'isVisible': true,
            });
            return http.Response(jsonEncode(records.single), 200);
          }
          expect(request.url.path, '/api/history/$owner');
          return http.Response(jsonEncode(records), 200);
        }),
      );
    },
  );
}
