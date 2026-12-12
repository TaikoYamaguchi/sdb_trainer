import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/feed/friendHistory.dart';
import 'package:sdb_trainer/pages/statistics/static_exercise.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/exercisesdata.dart' as defs;
import 'package:sdb_trainer/src/model/historydata.dart' as his;
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

import 'fixtures/synthetic_profile.dart';

class _Theme extends ThemeProvider {
  @override
  double get userFontSize => .8;
}

class _Defs extends ExercisesdataProvider {
  @override
  defs.Exercisesdata get exercisesdata =>
      defs.Exercisesdata(user_email: email, exercises: []);
}

class _Observer extends NavigatorObserver {
  final stack = <Route<dynamic>>[];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.add(route);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.remove(route);
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.remove(route);
}

Map<String, dynamic> record(
  double w, {
  String owner = email,
  int id = 37,
  bool one = false,
}) => {
  'id': id,
  'user_email': owner,
  'new_record': 0,
  'workout_time': 5,
  'comment_length': 0,
  'like': [],
  'nickname': 'demo',
  'exercises': [
    for (final n in ['f1', if (!one) 'f2'])
      {
        'name': n,
        'onerm': 12.0,
        'goal': 33.0,
        'date': null,
        'isCardio': false,
        'sets': [
          {
            'index': 1.0,
            'reps': 2,
            'weight': n == 'f1' ? w : 17.0,
            'ischecked': true,
          },
        ],
      },
  ],
};
http.Response reply(dynamic body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
const answer = {'id': 37, 'user_email': email};
void main() {
  const baseline = bool.fromEnvironment('CONTROL');
  final cases = <String>[
    'normal',
    'covered',
    'disposed',
    'empty',
    'partial-delete',
    'last-delete',
    if (!baseline) ...[
      'next edit',
      'undo',
      'new route',
      'refresh',
      'new account',
      'new epoch',
      'bad owner',
      'bad id',
      'missing after send',
      'duplicate read',
      'failed read',
      'success reverse',
      'double ascending',
      'third during GET',
      'same epoch provider swap',
      'parent finish overlaps',
      'delete after accepted edit',
      'parent reorder pending',
      'parent writes first',
      'parent alone',
      'parent reject',
      'refresh all source',
      'only all source',
      'obsolete before press',
      'parent reorder during ambiguous writes',
      'parent duplicate signatures after read',
      'parent survives cache replacement',
      'parent survives record removal',
      'parent survives plain replacement',
      'parent survives plain removal',
      'parent gear after replacement',
      'invalid nested read',
    ],
  ];
  for (final which in cases) {
    testWidgets('parent edit $which', (t) async {
      t.view.physicalSize = const Size(1200, 1800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      addTearDown(() {
        final account = AccountSessions.platform;
        account.cancel((epoch: account.epoch, generation: 1));
      });
      final users = UserdataProvider()..setUserdata(User.fromJson(userJson));
      final p = HistorydataProvider(),
          q = HistorydataProvider(),
          theme = _Theme(),
          defs = _Defs();
      final nav = GlobalKey<NavigatorState>(), obs = _Observer();
      final requests = <String>[],
          bodies = <dynamic>[],
          toasts = <dynamic>[],
          errors = <Object>[];
      final pend = <Completer<http.Response>>[],
          reads = <Completer<http.Response>>[];
      final messenger = t.binding.defaultBinaryMessenger;
      const secure = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      const toast = MethodChannel('PonnamKarthik/fluttertoast');
      messenger.setMockMethodCallHandler(
        secure,
        (c) async => c.method == 'sessionSnapshot'
            ? {
                'generation': 1,
                'state': 'active',
                'email': email,
                'token': 'synthetic',
              }
            : c.arguments['key'] == 'sdb_email'
            ? email
            : 'synthetic',
      );
      messenger.setMockMethodCallHandler(toast, (c) async {
        toasts.add(c.arguments['msg']);
        return true;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(secure, null);
        messenger.setMockMethodCallHandler(toast, null);
      });
      final one = which == 'last-delete';
      final duplicate = which == 'parent duplicate signatures after read';
      Map<String, dynamic> serverRow(double weight) {
        final row = record(weight, one: one);
        if (duplicate) row['exercises'][1]['name'] = 'f1';
        return row;
      }

      List<dynamic> nextData = [serverRow(10)];
      bool load = true;
      final client = MockClient((req) async {
        expect(req.url.host, '127.0.0.1');
        final path = req.url.path;
        if (load && req.method == 'GET') return reply(nextData);
        requests.add('${req.method} $path');
        if (req.method == 'GET') {
          expect(path, '/api/history/$email');
          reads.add(Completer());
          return reads.last.future;
        }
        if (req.method == 'PATCH') {
          expect(path, '/api/history/exercises/edit');
          bodies.add(jsonDecode(req.body));
        } else {
          expect(req.method, 'DELETE');
          expect(path, '/api/historyDelete/37');
          bodies.add(null);
        }
        pend.add(Completer());
        return pend.last.future;
      });
      Future<void> animate() async {
        await t.pump();
        await t.pump(const Duration(milliseconds: 600));
        await t.pump();
      }

      Future<void> fill(HistorydataProvider v) async {
        load = true;
        expect(await v.getdata(), true);
        expect(await v.getHistorydataAll(), true);
        load = false;
      }

      Future<void> enter(int n) async {
        await t.enterText(find.byType(TextField).first, n.toString());
        await t.pump();
      }

      Future<void> press() async {
        await runZonedGuarded(
          () => t.tap(find.text('운동 수정 하기')),
          (e, _) => errors.add(e),
        );
        await t.idle();
      }

      Widget app(HistorydataProvider current, his.SDBdata parent) =>
          MultiProvider(
            providers: [
              ChangeNotifierProvider<HistorydataProvider>.value(value: current),
              ChangeNotifierProvider<UserdataProvider>.value(value: users),
              ChangeNotifierProvider<ThemeProvider>.value(value: theme),
              ChangeNotifierProvider<ExercisesdataProvider>.value(value: defs),
            ],
            child: MaterialApp(
              navigatorObservers: [obs],
              navigatorKey: nav,
              home: FriendHistory(sdbdata: parent),
            ),
          );
      double cache(HistorydataProvider v) =>
          v.historydata.sdbdatas.first.exercises.first.sets.first.weight
              as double;
      await http.runWithClient(() async {
        await fill(p);
        await fill(q);
        final parent =
            (['only all source', 'refresh all source'].contains(which)
                        ? p.historydataAll
                        : p.historydata)
                    .sdbdatas
                    .first
                as his.SDBdata;
        if (['refresh all source', 'only all source'].contains(which)) {
          if (which == 'only all source') p.historydata.sdbdatas.clear();
          parent.exercises = parent.exercises.reversed.toList();
          parent.exercises[1].sets[0].weight = 27;
        }
        await t.pumpWidget(app(p, parent));
        await animate();
        await t.tap(find.text('수정'));
        await animate();
        if (which == 'parent gear after replacement') {
          nextData = [record(59)];
          await fill(p);
          await animate();
          await t.tap(find.byIcon(Icons.settings).first);
          await animate();
          expect(
            t
                .widget<StaticsExerciseDetails>(
                  find.byType(StaticsExerciseDetails),
                )
                .exercise
                .sets
                .first
                .weight,
            59,
          );
          await enter(62);
          await press();
          expect(pend.length, 1);
          expect(bodies[0]['exercises'][0]['sets'][0]['weight'], 62);
          pend[0].complete(reply(answer));
          await t.idle();
          await animate();
          expect(cache(p), 62);
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        void reorder() {
          final list = t.widget<ReorderableListView>(
            find.byType(ReorderableListView),
          );
          list.onReorderItem!(0, 1);
        }

        if (which == 'parent writes first' ||
            which == 'parent alone' ||
            which == 'parent reject') {
          reorder();
          await t.pump();
          await t.tap(find.text('완료'));
          await animate();
          expect(pend.length, 1);
          expect(bodies.first['exercises'][0]['name'], 'f2');
          if (which != 'parent writes first') {
            pend.single.complete(reply(which == 'parent reject' ? {} : answer));
            await t.idle();
            await animate();
            expect(
              toasts,
              which == 'parent reject' ? [' 입력을 확인해주세요'] : isEmpty,
            );
            expect(reads, isEmpty);
            await t.pumpWidget(const SizedBox());
            await t.pump(const Duration(seconds: 3));
            return;
          }
          await t.tap(find.text('수정'));
          await animate();
          await t.tap(find.byIcon(Icons.settings).first);
          await animate();
          await enter(47);
          await press();
          expect(pend.length, 2);
          expect(bodies[1]['exercises'][0]['name'], 'f2');
          expect(bodies[1]['exercises'][0]['sets'][0]['weight'], 47);
          pend[1].complete(reply(answer));
          await t.idle();
          pend[0].complete(reply(answer));
          await t.idle();
          await animate();
          expect(reads.length, 1);
          reads.single.complete(
            reply([
              {...record(10), 'exercises': bodies[1]['exercises']},
            ]),
          );
          await t.idle();
          await animate();
          expect(cache(p), 47);
          expect(toasts, [' 수정 완료']);
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        await t.tap(find.byIcon(Icons.settings).first);
        await animate();
        final editor = obs.stack.last;
        final open = t.widget<StaticsExerciseDetails>(
          find.byType(StaticsExerciseDetails),
        );
        if (baseline) {
          expect(identical(open.exercise, parent.exercises.first), true);
          expect(identical(open.origin_exercises, parent.exercises), true);
        }
        if (['refresh all source', 'only all source'].contains(which)) {
          await enter(47);
          await press();
          expect(pend.length, 1);
          expect(bodies.first['exercises'][0]['name'], 'f2');
          expect(bodies.first['exercises'][0]['sets'][0]['weight'], 47);
          expect(bodies.first['exercises'][1]['name'], 'f1');
          expect(bodies.first['exercises'][1]['sets'][0]['weight'], 27);
          pend.single.complete(reply(answer));
          await t.idle();
          await animate();
          expect(parent.exercises.first.name, 'f2');
          expect(parent.exercises.first.sets.first.weight, 47);
          if (which == 'only all source') {
            expect(p.historydata.sdbdatas, isEmpty);
          } else {
            expect(cache(p), 47);
            expect(
              identical(
                parent.exercises.first.sets.first,
                p.historydata.sdbdatas.first.exercises.first.sets.first,
              ),
              false,
            );
          }
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        if (which == 'obsolete before press') {
          final changed = record(84);
          (changed['exercises'] as List).removeAt(0);
          nextData = [changed];
          await fill(p);
          await animate();
          expect(p.historydata.sdbdatas.first.exercises.single.name, 'f2');
          await enter(41);
          await press();
          print(
            'OBSOLETE ' + jsonEncode({'requests': requests, 'bodies': bodies}),
          );
          expect(
            pend,
            isEmpty,
            reason: 'A fully replaced live record no longer contains the edited exercise; the detached list must not resurrect it.',
          );
          expect(editor.isCurrent, true);
          expect(toasts, isEmpty);
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        final deleting = which.endsWith('-delete');
        if (deleting) {
          await t.tap(find.byType(Checkbox));
          await t.pump();
        } else {
          await enter(23);
          expect(cache(p), baseline ? 23 : 10);
        }
        await press();
        expect(pend.length, 1);
        if (which != 'last-delete') {
          final body = bodies.first as Map<String, dynamic>;
          expect(body.keys.toSet(), {'id', 'email', 'exercises'});
          expect(body['id'], 37);
          expect(body['email'], email);
          if (deleting) {
            expect(body['exercises'].length, 1);
            expect(body['exercises'][0]['name'], 'f2');
          } else {
            expect(body['exercises'][0]['sets'][0]['weight'], 23);
            expect(body['exercises'][1]['sets'][0]['weight'], 17);
            expect(
              body['exercises'][0]['onerm'],
              closeTo(23 * (1 + 2 / 30), .00001),
            );
          }
        }
        if (deleting) {
          if (one) {
            expect(p.historydata.sdbdatas, isEmpty);
            expect(p.historydataAll.sdbdatas, isEmpty);
          } else {
            expect(parent.exercises.map((x) => x.name), ['f2']);
          }
        }
        if (which.startsWith('parent survives')) {
          nav.currentState!.pop();
          await animate();
          final ordered = !which.contains('plain');
          if (ordered) reorder();
          await animate();
          final removed = which.endsWith('removal');
          nextData = removed ? [] : [record(37)];
          await fill(p);
          await animate();
          pend[0].complete(reply(answer));
          await t.idle();
          await animate();
          if (removed) {
            expect(p.historydata.sdbdatas, isEmpty);
          } else {
            expect(cache(p), 23);
          }
          if (find.text('완료').evaluate().isNotEmpty) {
            await t.tap(find.text('완료'));
          } else {
            expect(removed, true);
          }
          await t.pump();
          await t.idle();
          print(
            'PARENT_REPLACEMENT ' +
                jsonEncode({
                  'removed': removed,
                  'bodies': bodies,
                  'cache': p.historydata.sdbdatas,
                  'toasts': toasts,
                }),
          );
          if (removed) {
            expect(
              pend.length,
              1,
              reason: 'An editor orphaned by complete cache removal cannot resurrect the missing row.',
            );
          } else {
            expect(pend.length, 2);
            expect(bodies[1]['exercises'][0]['name'], ordered ? 'f2' : 'f1');
            expect(
              bodies[1]['exercises'][ordered ? 1 : 0]['sets'][0]['weight'],
              23,
              reason: 'Parent reorder must incorporate the acknowledged child value from the matching replacement cache row.',
            );
            pend[1].complete(reply(answer));
            await t.idle();
            await animate();
          }
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        if (which == 'parent reorder during ambiguous writes' || duplicate) {
          await enter(49);
          await press();
          nav.currentState!.pop();
          await animate();
          reorder();
          await animate();
          pend[1].complete(reply(answer));
          await t.idle();
          pend[0].complete(reply(answer));
          await t.idle();
          expect(reads.length, 1);
          reads.single.complete(reply([serverRow(49)]));
          await t.idle();
          await animate();
          expect(cache(p), 49);
          expect(toasts, isEmpty);
          await t.tap(find.text('완료'));
          await t.pump();
          await t.idle();
          print(
            'REORDER_AFTER_READ ' +
                jsonEncode({
                  'cache': p.historydata.sdbdatas,
                  'bodies': bodies,
                  'reads': reads.length,
                }),
          );
          if (duplicate) {
            expect(
              pend.length,
              2,
              reason: 'An ambiguous fresh identity cannot authorize a stale whole-list write.',
            );
            expect(toasts.length, 1);
            expect(find.text('완료'), findsOneWidget);
            reorder();
            await animate();
            await t.tap(find.text('완료'));
            await t.pump();
            await t.idle();
          }
          expect(pend.length, 3);
          expect(bodies[2]['exercises'][0]['name'], duplicate ? 'f1' : 'f2');
          expect(bodies[2]['exercises'][0]['sets'][0]['weight'], 17);
          expect(
            bodies[2]['exercises'][1]['sets'][0]['weight'],
            49,
            reason: 'The parent only reordered; the scoped read established the value, which the next full PATCH must preserve.',
          );
          pend[2].complete(reply(answer));
          await t.idle();
          await animate();
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        if (which == 'covered' || which == 'new route') {
          nav.currentState!.push(
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: 'cover'),
              builder: (_) => which == 'covered'
                  ? const Text('cover')
                  : StaticsExerciseDetails(
                      exercise: parent.exercises.first,
                      origin_exercises: parent.exercises,
                      index: 0,
                      history_id: 37,
                    ),
            ),
          );
          await animate();
        }
        if (which == 'disposed' ||
            which == 'parent finish overlaps' ||
            which == 'parent reorder pending') {
          nav.currentState!.pop();
          await animate();
          expect(editor.isActive, false);
        }
        if (which == 'next edit' || which == 'undo') {
          await enter(44);
          if (which == 'undo') await enter(23);
        }
        if (which == 'new account') {
          users.setUserdata(
            User.fromJson({...userJson, 'email': 'other@example.invalid'}),
          );
        }
        if (which == 'new epoch') {
          final a = AccountSessions.platform;
          a.cancel((epoch: a.epoch, generation: 1));
        }
        if (which == 'same epoch provider swap') {
          await t.pumpWidget(app(q, parent));
          await animate();
        }
        if (which == 'refresh' || which == 'missing after send') {
          nextData = which == 'refresh'
              ? [record(71), record(54, owner: 'other@example.invalid', id: 73)]
              : [];
          await fill(p);
          await animate();
        }
        if (which == 'parent reorder pending') {
          reorder();
          await animate();
          pend.single.complete(reply(answer));
          await t.idle();
          await animate();
          expect(cache(p), 23);
          expect(toasts, isEmpty);
          await t.tap(find.text('완료'));
          await t.pump();
          expect(pend.length, 2);
          expect(bodies[1]['exercises'].map((e) => e['name']).toList(), [
            'f2',
            'f1',
          ]);
          expect(
            bodies[1]['exercises'][1]['sets'][0]['weight'],
            23,
            reason: 'Parent changed order only; committing it should retain the confirmed child edit.',
          );
          pend[1].complete(reply(answer));
          await t.idle();
          await animate();
          expect(p.historydata.sdbdatas.first.exercises.first.name, 'f2');
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        if (which == 'parent finish overlaps') {
          final list = t.widget<ReorderableListView>(
            find.byType(ReorderableListView),
          );
          list.onReorderItem!(0, 1);
          await t.pump();
          await t.tap(find.text('완료'));
          await t.pump();
          await t.idle();
          expect(pend.length, 2);
          expect(bodies[1]['exercises'][0]['name'], 'f2');
          pend[1].complete(reply(answer));
          await t.idle();
          pend[0].complete(reply(answer));
          await t.idle();
          await animate();
          print(
            'MIXED ' +
                jsonEncode({
                  'requests': requests,
                  'cache': cache(p),
                  'toasts': toasts,
                  'reads': reads.length,
                }),
          );
          expect(
            reads.length,
            1,
            reason: 'Two accepted whole-list writes from the detail and its actual parent have unknown authoritative order.',
          );
          reads.single.complete(
            reply([
              {...record(10), 'exercises': bodies[1]['exercises']},
            ]),
          );
          await t.idle();
          expect(p.historydata.sdbdatas.first.exercises.first.name, 'f2');
          expect(toasts, isEmpty);
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
          return;
        }
        final multiple = [
          'success reverse',
          'double ascending',
          'duplicate read',
          'failed read',
          'invalid nested read',
          'third during GET',
        ].contains(which);
        if (multiple) {
          await enter(31);
          await press();
          expect(pend.length, 2);
          final first = which == 'double ascending' ? 0 : 1;
          pend[first].complete(reply(answer));
          await t.idle();
          expect(reads, isEmpty);
          expect(cache(p), 10);
          pend[1 - first].complete(reply(answer));
          await t.idle();
          expect(reads.length, 1);
          if (which == 'third during GET') {
            await enter(49);
            await press();
            expect(pend.length, 3);
            reads.first.complete(reply([record(101)]));
            await t.idle();
            expect(cache(p), 10);
            pend[2].complete(reply(answer));
            await t.idle();
            expect(reads.length, 2);
          }
          final server = record(83);
          if (which == 'invalid nested read')
            server['exercises'][0]['sets'][0]['index'] = 'malformed';
          reads.last.complete(
            which == 'failed read'
                ? http.Response('', 502)
                : reply([server, if (which == 'duplicate read') record(91)]),
          );
        } else {
          final ack = which == 'empty'
              ? {}
              : which == 'bad owner'
              ? {...answer, 'user_email': 'other@example.invalid'}
              : which == 'bad id'
              ? {...answer, 'id': 912}
              : answer;
          pend.single.complete(reply(ack));
        }
        await t.idle();
        if (baseline && which == 'last-delete') {
          await t.pump();
          expect(t.takeException(), isA<RangeError>());
          await t.pump(const Duration(milliseconds: 600));
        } else {
          await animate();
        }
        print(
          'REVIEW ' +
              jsonEncode({
                'case': which,
                'requests': requests,
                'wire': bodies,
                'p': p.historydata?.sdbdatas,
                'q': q.historydata?.sdbdatas,
                'toast': toasts,
                'editorCurrent': editor.isCurrent,
                'editorActive': editor.isActive,
                'errors': errors.map((e) => e.toString()).toList(),
              }),
        );
        if (!deleting) {
          if (baseline) {
            expect(errors.isEmpty, which != 'disposed');
            expect(
              obs.stack.length,
              which == 'empty' || which == 'covered' ? 2 : 1,
            );
          } else {
            expect(errors, isEmpty);
            if (which == 'missing after send')
              expect(p.historydata.sdbdatas, isEmpty);
            else if ([
              'empty',
              'bad owner',
              'bad id',
              'new epoch',
              'duplicate read',
              'failed read',
              'invalid nested read',
            ].contains(which)) {
              expect(cache(p), 10);
            } else {
              expect(cache(p), multiple ? 83 : 23);
            }
            expect(cache(q), 10);
            if (['new route', 'covered'].contains(which)) {
              expect(obs.stack.length, 3);
              expect(obs.stack.last.settings.name, 'cover');
              expect(toasts, isEmpty);
            }
            if ([
              'next edit',
              'undo',
              'empty',
              'bad owner',
              'bad id',
              'new epoch',
              'new account',
              'duplicate read',
              'failed read',
              'invalid nested read',
              'same epoch provider swap',
            ].contains(which)) {
              expect(editor.isCurrent, true);
              if (which == 'undo' || which == 'next edit')
                expect(
                  t
                      .widget<TextField>(find.byType(TextField).first)
                      .controller!
                      .text,
                  which == 'undo' ? '23' : '44',
                );
            }
            if (['normal', 'refresh'].contains(which)) {
              expect(editor.isActive, false);
              expect(toasts, [' 수정 완료']);
            }
            if (which == 'delete after accepted edit') {
              expect(editor.isActive, false);
              await t.tap(find.byIcon(Icons.settings).first);
              await animate();
              await t.tap(find.byType(Checkbox));
              await t.pump();
              await press();
              expect(requests, [
                'PATCH /api/history/exercises/edit',
                'PATCH /api/history/exercises/edit',
              ]);
              expect(bodies[1]['exercises'].map((e) => e['name']).toList(), [
                'f2',
              ]);
              expect(p.historydata.sdbdatas.first.exercises.single.name, 'f2');
              expect(
                p.historydataAll.sdbdatas.first.exercises.single.name,
                'f2',
              );
              pend[1].complete(reply(answer));
              await t.idle();
              await animate();
            }
            if (which == 'empty') expect(toasts, [' 입력을 확인해주세요']);
            if (which == 'disposed') expect(toasts, isEmpty);
            if (multiple)
              expect(pend.length, which == 'third during GET' ? 3 : 2);
            if (which == 'invalid nested read') {
              await enter(66);
              await press();
              expect(pend.length, 3);
              pend[2].complete(reply(answer));
              await t.idle();
              await animate();
              expect(reads.length, 1);
              expect(cache(p), 66);
              expect(editor.isActive, false);
            }
          }
        } else {
          expect(errors, isEmpty);
          expect(editor.isActive, false);
        }
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, () => client);
    });
  }
}
