import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/src/model/historydata.dart' as hist;
import 'package:sdb_trainer/pages/statistics/review_async_stats.dart' as stats;

class Trace {
  final String target;
  Trace(this.target);
  String owner = 'A';
  final events = <String>[];
  void note(String what) => events.add('$owner/$what');
  dynamic state;
  dynamic get userdata => this;
  String get email => '$owner@fixture.invalid';
  hist.Exercises get exercise => hist.Exercises.fromJson({
    'name': 'fixture',
    'sets': [
      {'index': 0.0, 'weight': 20.0, 'reps': 4, 'ischecked': false},
    ],
  });
  List<hist.Exercises> get remaining =>
      target == 'stats-last' ? [] : [exercise];
  void deleteExercisedata(int id, int index) => note('deleteExercisedata');
  void deleteHistorydata(int id) => note('deleteHistorydata');
}

class NavLog extends NavigatorObserver {
  final records = <String>[];
  @override
  void didPop(Route route, Route? previousRoute) =>
      records.add('pop:${route.settings.name}');
  @override
  void didPush(Route route, Route? previousRoute) =>
      records.add('push:${route.settings.name}');
  @override
  void didRemove(Route route, Route? previousRoute) =>
      records.add('remove:${route.settings.name}');
}

Route<void> page(String name, Widget child) => PageRouteBuilder<void>(
  settings: RouteSettings(name: name),
  pageBuilder: (_, __, ___) => child,
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
);
void main() {
  for (final target in ['stats-some', 'stats-last']) {
    for (final mode in ['active', 'covered', 'disposed', 'rejected']) {
      testWidgets('$target/$mode', (tester) async {
        final trace = Trace(target);
        final messages = tester.binding.defaultBinaryMessenger;
        messages.setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (c) async => c.method == 'sessionSnapshot'
              ? {
                  'generation': 1,
                  'state': 'active',
                  'email': 'A@fixture.invalid',
                  'token': 'synthetic',
                }
              : 'synthetic',
        );
        messages.setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (c) async {
            trace.note('toast');
            return true;
          },
        );
        final nav = GlobalKey<NavigatorState>();
        final obs = NavLog();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: nav,
            navigatorObservers: [obs],
            home: const SizedBox(),
          ),
        );
        final stateRoute = page('source', stats.ReviewWidget(trace));
        nav.currentState!.push(stateRoute);
        await tester.pumpAndSettle();
        final sends = <Map<String, dynamic>>[];
        final reply = Completer<http.Response>();
        final client = MockClient((r) async {
          if (r.url.host != '127.0.0.1') throw StateError('unexpected host');
          sends.add({
            'method': r.method,
            'path': r.url.path,
            'body': r.body.isEmpty ? null : jsonDecode(r.body),
          });
          return reply.future;
        });
        final errors = <String>[];
        runZonedGuarded(
          () =>
              http.runWithClient(() => trace.state.sendReview(), () => client),
          (err, stack) => errors.add(err.toString().split('\n').first),
        );
        await tester.idle();
        expect(sends.length, 1);
        if (mode == 'covered') {
          nav.currentState!.push(page('unrelated', const SizedBox()));
          await tester.pumpAndSettle();
        }
        if (mode == 'disposed') {
          nav.currentState!.pushReplacement(
            page('replacement', const SizedBox()),
          );
          await tester.pumpAndSettle();
        }
        final before = List.of(trace.events);
        obs.records.clear();
        final payload = mode == 'rejected'
            ? <String, dynamic>{}
            : {
                'id': 7,
                'user_email': 'A@fixture.invalid',
                'exercises': [],
                'new_record': 0,
                'workout_time': 20,
                'like': [],
                'comment_length': 0,
              };
        reply.complete(http.Response(jsonEncode(payload), 200));
        await tester.idle();
        final row = {
          'target': target,
          'mode': mode,
          'request': sends.single,
          'before': before,
          'after': trace.events.skip(before.length).toList(),
          'nav': obs.records.toList(),
          'mounted': trace.state.mounted,
          'errors': errors,
        };
        final expectedFailure = mode == 'disposed';
        expect(errors.isEmpty, !expectedFailure);
        if (expectedFailure) expect(errors.single, contains('unmounted'));
        if (mode == 'covered') {
          expect(obs.records.first, 'pop:unrelated');
          if (target == 'stats-last')
            expect(obs.records, ['pop:unrelated', 'pop:source']);
        } else if (mode == 'active') {
          expect(obs.records.first, 'pop:source');
        } else {
          expect(obs.records, isEmpty);
        }
        expect(
          sends.single['method'],
          target == 'stats-some' ? 'PATCH' : 'DELETE',
        );
        expect(
          trace.events.where((v) => v == 'A/deleteExercisedata'),
          hasLength(1),
        );
        expect(
          trace.events.where((v) => v == 'A/deleteHistorydata'),
          hasLength(target == 'stats-last' ? 1 : 0),
        );
        print('ASYNC-OBS ' + jsonEncode(row));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        messages.setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          null,
        );
        messages.setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          null,
        );
      });
    }
  }
}
