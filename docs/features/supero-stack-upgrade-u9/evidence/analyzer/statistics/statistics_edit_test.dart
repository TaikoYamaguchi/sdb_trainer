import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTimerPicker;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/statistics/static_exercise.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/historydata.dart' as model;
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

import 'fixtures/synthetic_profile.dart';

const owner = 'athlete@fixture.invalid';
const foreign = 'other@fixture.invalid';

Map<String, dynamic> exercise(String name, double weight) => {
  'name': name,
  'sets': [
    {'index': 0.0, 'weight': weight, 'reps': 1, 'ischecked': true},
  ],
  'onerm': weight,
  'goal': 80.0,
  'date': '2025-01-01',
  'isCardio': false,
};

Map<String, dynamic> row(double weight, {int id = 7, String email = owner}) => {
  'id': id,
  'user_email': email,
  'date': '2025-01-01',
  'new_record': 0,
  'workout_time': 30,
  'like': [],
  'comment_length': 0,
  'exercises': [exercise('press', weight), exercise('lift', 70.0)],
};

class _History extends HistorydataProvider {
  model.SDBdataList get mine => historydata;
  model.SDBdataList get all => historydataAll;
}

class _Theme extends ThemeProvider {
  @override
  double get userFontSize => 0.8;
}

void main() {
  const control = bool.fromEnvironment('STATS_CONTROL');
  for (final scenario in [
    'active',
    'empty',
    'covered',
    'dismissed',
    if (!control) ...[
      'covered empty',
      'dismissed empty',
      'changed draft',
      'undo',
      'replaced route',
      'retained state',
      'replace history',
      'dispose history',
      'replace users',
      'epoch',
      'refresh',
      'missing',
      'foreign reply',
      'foreign id',
      'invalid JSON',
      'HTTP failure',
      'overlap forward',
      'overlap reverse',
      'overlap empty',
      'overlap missing',
      'overlap ambiguous',
      'read failed',
      'read superseded',
      'read stale',
      'replace before press',
      'root covered',
      'tab hidden',
      'picker replacement',
    ],
  ]) {
    testWidgets('statistics edit / $scenario', (tester) async {
      tester.view.physicalSize = const Size(1100, 1700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final provider = _History();
      final replacement = _History();
      final users = UserdataProvider()
        ..setUserdata(User.fromJson({...userJson, 'email': owner}));
      final nextUsers = UserdataProvider()
        ..setUserdata(User.fromJson({...userJson, 'email': foreign}));
      final theme = _Theme();
      final nav = GlobalKey<NavigatorState>();
      final nestedNav = GlobalKey<NavigatorState>();
      final nested = ['root covered', 'tab hidden'].contains(scenario);
      int tab = 0;
      late StateSetter updateTab;
      final toasts = <String>[], errors = <Object>[];
      final patches = <Map<String, dynamic>>[];
      final writes = <Completer<http.Response>>[],
          reads = <Completer<http.Response>>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      const toast = MethodChannel('PonnamKarthik/fluttertoast');
      messenger.setMockMethodCallHandler(toast, (call) async {
        toasts.add((call.arguments['msg'] as String).trim());
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(toast, null));
      final client = MockClient((request) async {
        expect(request.url.host, '127.0.0.1');
        if (request.method == 'PATCH') {
          expect(request.url.path, '/api/history/exercises/edit');
          expect(request.headers['Content-Type'], 'application/json');
          patches.add(jsonDecode(request.body) as Map<String, dynamic>);
          writes.add(Completer<http.Response>());
          return writes.last.future;
        }
        expect(request.method, 'GET');
        expect(request.url.path, '/api/history/$owner');
        reads.add(Completer<http.Response>());
        return reads.last.future;
      });
      const storage = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      messenger.setMockMethodCallHandler(storage, (call) async => owner);
      addTearDown(() => messenger.setMockMethodCallHandler(storage, null));
      final initializer = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.host, '127.0.0.1');
        final records = switch (request.url.path) {
          '/api/history/$owner' => [row(20), row(11, id: 8)],
          '/api/history' => [row(20), row(33, email: foreign)],
          _ => throw StateError('Unexpected seed request'),
        };
        if (scenario == 'picker replacement') {
          records.first['exercises'][0]['isCardio'] = true;
        }
        return http.Response(jsonEncode(records), 200);
      });
      await http.runWithClient(() async {
        for (final history in [provider, replacement]) {
          expect(await history.getdata(), true);
          expect(await history.getHistorydataAll(), true);
        }
      }, () => initializer);
      final record = provider.mine.sdbdatas.first;
      var editing = record;
      late StateSetter rebuildForm;
      Widget editor() => StatefulBuilder(
        builder: (_, setState) {
          rebuildForm = setState;
          return StaticsExerciseDetails(
            exercise: editing.exercises.first,
            index: 0,
            origin_exercises: editing.exercises,
            history_id: editing.id,
          );
        },
      );
      Widget app(_History current, UserdataProvider account) => MultiProvider(
        providers: [
          ChangeNotifierProvider<HistorydataProvider>.value(value: current),
          ChangeNotifierProvider<UserdataProvider>.value(value: account),
          ChangeNotifierProvider<ThemeProvider>.value(value: theme),
        ],
        child: MaterialApp(
          navigatorKey: nav,
          home: nested
              ? StatefulBuilder(
                  builder: (_, change) {
                    updateTab = change;
                    return IndexedStack(
                      index: tab,
                      children: [
                        Navigator(
                          key: nestedNav,
                          onGenerateRoute: (_) => MaterialPageRoute<void>(
                            builder: (_) => const SizedBox(),
                          ),
                        ),
                        const Text('next tab'),
                      ],
                    );
                  },
                )
              : const SizedBox(),
        ),
      );
      Future<void> frames() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();
      }

      MaterialPageRoute<void> route(Widget child) =>
          MaterialPageRoute(builder: (_) => child);
      Future<void> input(String value) async {
        await tester.enterText(find.byType(TextField).first, value);
        await tester.pump();
      }

      Future<void> press() async {
        await runZonedGuarded(
          () => tester.tap(find.text('운동 수정 하기')),
          (e, _) => errors.add(e),
        );
        await tester.pump();
      }

      void ack(int index, {Object? body}) => writes[index].complete(
        http.Response(jsonEncode(body ?? {'id': 7, 'user_email': owner}), 200),
      );
      double weight(model.SDBdata entry) =>
          entry.exercises.first.sets.first.weight;
      var notifications = 0;
      provider.addListener(() => notifications++);
      await http.runWithClient(() async {
        await tester.pumpWidget(app(provider, users));
        final source = route(editor());
        (nested ? nestedNav : nav).currentState!.push(source);
        await frames();
        if (scenario == 'replace before press') {
          await tester.pumpWidget(app(replacement, users));
          await frames();
        }
        await input('40');
        if (!control) expect(weight(record), 20);
        await press();
        expect(patches.single, {
          'id': 7,
          'email': owner,
          'exercises': [
            {
              ...exercise('press', 40),
              'isCardio': scenario == 'picker replacement',
            },
            exercise('lift', 70),
          ],
        });
        if (scenario == 'root covered') {
          nav.currentState!.push(route(const Text('root cover')));
          await frames();
          expect(source.isCurrent, true);
        } else if (scenario == 'tab hidden') {
          updateTab(() => tab = 1);
          await frames();
          expect(source.isCurrent, true);
        } else if (scenario == 'picker replacement') {
          await tester.tap(find.text('00:00:01'));
          await frames();
          final oldPicker = tester.widget<CupertinoTimerPicker>(
            find.byType(CupertinoTimerPicker),
          );
          rebuildForm(() => editing = provider.mine.sdbdatas[1]);
          await frames();
          oldPicker.onTimerDurationChanged(const Duration(seconds: 99));
          nav.currentState!.pop();
          await frames();
          expect(
            tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!
                .text,
            isEmpty,
          );
          expect(
            tester
                .widget<TextField>(find.byType(TextField).at(1))
                .decoration!
                .hintText,
            '1',
          );
        } else if (scenario.startsWith('covered')) {
          nav.currentState!.push(route(const Text('cover')));
          await frames();
        } else if (scenario.startsWith('dismissed') ||
            scenario == 'replaced route') {
          nav.currentState!.pop();
          await frames();
          if (scenario == 'replaced route') {
            nav.currentState!.push(route(editor()));
            await frames();
            await input('51');
          }
        } else if (scenario == 'changed draft' || scenario == 'undo') {
          await input('51');
          if (scenario == 'undo') await input('40');
        } else if (scenario == 'retained state') {
          rebuildForm(() => editing = provider.mine.sdbdatas[1]);
          await frames();
          await input('55');
        } else if (scenario == 'replace history' ||
            scenario == 'dispose history') {
          await tester.pumpWidget(app(replacement, users));
          await frames();
          if (scenario == 'dispose history') provider.dispose();
        } else if (scenario == 'replace users') {
          await tester.pumpWidget(app(provider, nextUsers));
          await frames();
        } else if (scenario == 'epoch') {
          final sessions = AccountSessions.platform;
          sessions.cancel((epoch: sessions.epoch, generation: 1));
        } else if (scenario == 'refresh' || scenario == 'missing') {
          provider.mine.sdbdatas[0] = model.SDBdata.fromJson(
            row(28, id: scenario == 'refresh' ? 7 : 9),
          );
          if (scenario == 'missing') provider.all.sdbdatas.removeAt(0);
        }
        if (scenario.startsWith('overlap') || scenario.startsWith('read ')) {
          await input('52');
          await press();
          expect(patches[1]['exercises'][0]['sets'][0]['weight'], 52);
          if (scenario == 'overlap reverse') {
            ack(1);
            await frames();
            ack(0);
          } else {
            ack(0);
            await frames();
            if (scenario == 'overlap ambiguous') {
              writes[1].complete(http.Response('invalid', 200));
            } else {
              ack(1, body: scenario == 'overlap empty' ? {} : null);
            }
          }
          await frames();
          if (scenario == 'overlap empty') {
            expect(reads, isEmpty);
            expect(weight(record), 40);
            expect(source.isCurrent, isTrue);
            expect(toasts, ['입력을 확인해주세요']);
          } else {
            expect(reads, hasLength(1));
            if (scenario == 'read superseded') {
              await input('63');
              await press();
              reads[0].complete(http.Response(jsonEncode([row(71)]), 200));
              await frames();
              expect(weight(record), 20);
              ack(2);
              await frames();
              expect(reads, hasLength(2));
            }
            if (scenario == 'read stale') {
              final sessions = AccountSessions.platform;
              sessions.cancel((epoch: sessions.epoch, generation: 1));
            }
            reads.last.complete(
              scenario == 'read failed'
                  ? http.Response('down', 503)
                  : http.Response(
                      jsonEncode(
                        scenario == 'overlap missing'
                            ? [row(90, email: foreign)]
                            : [row(77)],
                      ),
                      200,
                    ),
            );
            await frames();
            final confirmed = ![
              'read failed',
              'overlap missing',
              'read stale',
            ].contains(scenario);
            expect(weight(record), confirmed ? 77 : 20);
            expect(notifications, confirmed ? 1 : 0);
            expect(
              source.isCurrent,
              !confirmed || scenario == 'overlap ambiguous',
            );
            expect(
              toasts,
              confirmed && scenario != 'overlap ambiguous'
                  ? ['수정 완료']
                  : isEmpty,
            );
          }
          expect(patches, hasLength(scenario == 'read superseded' ? 3 : 2));
        } else {
          if (scenario == 'invalid JSON' || scenario == 'HTTP failure') {
            writes.single.complete(
              http.Response('invalid', scenario == 'HTTP failure' ? 503 : 200),
            );
          } else {
            ack(
              0,
              body: scenario.contains('empty')
                  ? {}
                  : scenario == 'foreign reply'
                  ? {'user_email': foreign}
                  : scenario == 'foreign id'
                  ? {'id': 99, 'user_email': owner}
                  : null,
            );
          }
          await frames();
          if (control) {
            expect(
              source.isCurrent,
              scenario == 'empty' || scenario == 'covered',
            );
            expect(toasts, [scenario == 'empty' ? '입력을 확인해주세요' : '수정 완료']);
            expect(errors.length, scenario == 'dismissed' ? 1 : 0);
          } else {
            final reject =
                scenario.contains('empty') || scenario.startsWith('foreign');
            final error =
                scenario == 'invalid JSON' || scenario == 'HTTP failure';
            final working =
                !reject &&
                !error &&
                !['dispose history', 'epoch', 'missing'].contains(scenario);
            final current = scenario == 'replace before press'
                ? replacement
                : provider;
            final mine = current.mine.sdbdatas.first;
            expect(
              weight(mine),
              working
                  ? 40
                  : scenario == 'missing'
                  ? 28
                  : 20,
            );
            expect(weight(provider.all.sdbdatas.last), 33);
            if (scenario != 'missing')
              expect(weight(current.all.sdbdatas.first), working ? 40 : 20);
            expect(
              notifications,
              working && identical(current, provider) ? 1 : 0,
            );
            if (scenario == 'replace before press') expect(weight(record), 20);
            if (scenario == 'refresh') expect(weight(record), 20);
            if (scenario == 'replaced route' ||
                scenario == 'changed draft' ||
                scenario == 'retained state' ||
                scenario == 'undo') {
              final field = tester.widget<TextField>(
                find.byType(TextField).first,
              );
              expect(
                field.controller!.text,
                scenario == 'retained state'
                    ? '55'
                    : scenario == 'undo'
                    ? '40'
                    : '51',
              );
            }
            final closes = [
              'active',
              'refresh',
              'replace before press',
            ].contains(scenario);
            if (closes ||
                scenario.startsWith('dismissed') ||
                scenario == 'replaced route') {
              expect(source.isActive, isFalse);
            } else if (scenario.startsWith('covered')) {
              expect(source.isActive, isTrue);
              expect(find.text('cover'), findsOneWidget);
            } else {
              expect(source.isCurrent, isTrue);
            }
            expect(
              toasts,
              closes
                  ? ['수정 완료']
                  : scenario == 'empty'
                  ? ['입력을 확인해주세요']
                  : isEmpty,
            );
            expect(errors.length, error ? 1 : 0);
          }
          expect(writes, hasLength(1));
          expect(reads, isEmpty);
        }
        if (!control &&
            (scenario.startsWith('overlap') || scenario.startsWith('read '))) {
          expect(errors.length, scenario == 'overlap ambiguous' ? 1 : 0);
        }
        await tester.pumpWidget(const SizedBox());
        await frames();
      }, () => client);
    });
  }
}
