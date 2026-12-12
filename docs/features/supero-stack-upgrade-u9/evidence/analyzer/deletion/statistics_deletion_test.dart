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
import 'package:sdb_trainer/src/model/exercisesdata.dart' as catalog;
import 'package:sdb_trainer/src/model/historydata.dart' as model;
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'fixtures/synthetic_profile.dart';
import 'parent_editor_test.dart' show record, reply, answer;

class _Theme extends ThemeProvider {
  @override
  double get userFontSize => .8;
}

class _Catalog extends ExercisesdataProvider {
  @override
  catalog.Exercisesdata get exercisesdata =>
      catalog.Exercisesdata(user_email: email, exercises: []);
}

class _Routes extends NavigatorObserver {
  final stack = <Route<dynamic>>[];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => stack.add(route);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => stack.remove(route);
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => stack.remove(route);
}

void main() {
  final cases = <({bool last, bool save, String mode})>[
    for (final last in [false, true])
      for (final save in [false, true])
        for (final mode in ['active', 'double', 'empty', 'covered', 'disposed'])
          (last: last, save: save, mode: mode),
    for (final last in [false, true])
      for (final mode in ['foreign owner', 'foreign id', 'malformed', 'non-200',
          'root cover', 'hidden tab', 'provider swap', 'account switch', 'new epoch',
          'draft changed', 'missing origin', 'missing secondary', 'duplicate row'])
        (last: last, save: false, mode: mode),
    for (final mode in ['reordered', 'shared list', 'shared row', 'refreshed', 'unrelated only',
        'stale partial', 'disagree', 'ambiguous repeated', 'distinct same name', 'shared repeated',
        'edit first', 'parent first', 'edit first covered', 'edit first disposed',
        'prior ambiguous', 'delete first parent', 'delete first detail', 'later edited base'])
      (last: false, save: false, mode: mode),
    (last: true, save: false, mode: 'secondary sibling'),
    (last: true, save: false, mode: 'credential switch'),
  ];
  for (final c in cases) {
    final mode = c.mode;
    testWidgets('delete ${c.last ? "final" : "partial"} via ${c.save ? "Save" : "Delete"} / $mode', (t) async {
      t.view.physicalSize = const Size(1200, 1800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final account = AccountSessions.platform;
      addTearDown(() => account.cancel((epoch: account.epoch, generation: 1)));
      final users = UserdataProvider()..setUserdata(User.fromJson(userJson));
      final history = HistorydataProvider(), replacement = HistorydataProvider();
      final root = GlobalKey<NavigatorState>(), nested = GlobalKey<NavigatorState>();
      final rootRoutes = _Routes(), nestedRoutes = _Routes();
      final tab = ValueNotifier(0);
      final messenger = t.binding.defaultBinaryMessenger;
      const store = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
      const toast = MethodChannel('PonnamKarthik/fluttertoast');
      final toasts = <String>[], errors = <Object>[];
      var holdCredential = false;
      final credential = Completer<void>();
      messenger.setMockMethodCallHandler(store, (call) async {
        if (holdCredential && call.arguments?['key'] == 'sdb_token') await credential.future;
        if (call.method == 'sessionSnapshot') {
          return {'state':'active', 'generation':1, 'email':email, 'token':'fixture-test'};
        }
        return call.arguments['key'] == 'sdb_email' ? email : 'fixture-test';
      });
      messenger.setMockMethodCallHandler(toast, (call) async {
        toasts.add((call.arguments['msg'] as String).trim());
        return true;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(store, null);
        messenger.setMockMethodCallHandler(toast, null);
        if (!credential.isCompleted) credential.complete();
        tab.dispose();
      });

      final methods = <String>[], bodies = <dynamic>[], pending = <Completer<http.Response>>[];
      List<dynamic> seed = [];
      var loading = true;
      final client = MockClient((request) async {
        expect(request.url.host, '127.0.0.1');
        if (loading && request.method == 'GET') return reply(seed);
        methods.add(request.method);
        if (request.method == 'PATCH') {
          expect(request.url.path, '/api/history/exercises/edit');
          final body = jsonDecode(request.body);
          expect(body.keys.toSet(), {'id','email','exercises'});
          expect([body['id'], body['email']], [37,email]);
          bodies.add(body['exercises']);
        } else {
          expect(request.method, 'DELETE');
          expect(request.url.path, '/api/historyDelete/37');
          expect(request.headers['authorization'], 'Bearer fixture-test');
          expect(request.body, isEmpty);
          bodies.add(null);
        }
        pending.add(Completer());
        return pending.last.future;
      });
      final isNested = ['root cover','hidden tab'].contains(mode);
      final nav = isNested ? nested : root;
      final routes = isNested ? nestedRoutes : rootRoutes;
      MaterialPageRoute<void> route(Widget child) => MaterialPageRoute(builder: (_) => child);
      final home = isNested ? ValueListenableBuilder<int>(valueListenable: tab,
        builder: (_, index, _) => IndexedStack(index: index, children: [
          Navigator(key: nested, observers:[nestedRoutes],
              onGenerateRoute: (_) => route(const SizedBox())),
          const Text('another tab'),
        ])) : const SizedBox();
      final theme = _Theme(), defs = _Catalog();
      Widget app(HistorydataProvider current) => MultiProvider(providers: [
        ChangeNotifierProvider<UserdataProvider>.value(value:users),
        ChangeNotifierProvider<HistorydataProvider>.value(value:current),
        ChangeNotifierProvider<ThemeProvider>.value(value:theme),
        ChangeNotifierProvider<ExercisesdataProvider>.value(value:defs),
      ], child:MaterialApp(navigatorKey:root,navigatorObservers:[rootRoutes],home:home));
      Future<void> frames() async {
        await t.pump();
        await t.pump(const Duration(milliseconds:600));
        await t.pump();
      }
      Future<void> tap(String text) async {
        await runZonedGuarded(() => t.tap(find.text(text)), (error, _) => errors.add(error));
        await frames();
      }
      final mine = () => history.historydata as model.SDBdataList;
      final all = () => history.historydataAll as model.SDBdataList;
      List<dynamic> contents(model.SDBdataList feed) =>
          jsonDecode(jsonEncode(feed.sdbdatas.map((r) => r.exercises).toList())) as List;
      Map<String,dynamic> fixture({bool? one}) {
        final data = record(10, one:one ?? c.last);
        if (['ambiguous repeated','distinct same name','shared repeated'].contains(mode)) {
          data['exercises'][1]['name'] = 'f1';
          if (mode == 'distinct same name') data['exercises'][1]['date'] = '2025-06-01';
        }
        return data;
      }

      await http.runWithClient(() async {
        seed = [fixture()];
        expect(await history.getdata(),true);
        expect(await replacement.getdata(),true);
        if (mode == 'reordered') {
          seed = [fixture()];
          final exercises = (seed.single['exercises'] as List);
          final target = exercises.removeAt(0);
          exercises[0]['goal'] = 70.0;
          exercises.add(target);
        }
        if (mode == 'secondary sibling') seed = [fixture(one:false)];
        if (mode == 'missing secondary') seed = [];
        if (mode == 'duplicate row') seed = [fixture(),fixture()];
        if (mode == 'disagree') seed = [fixture(one:true)];
        expect(await history.getHistorydataAll(),true);
        expect(await replacement.getHistorydataAll(),true);
        final row = mine().sdbdatas.first;
        if (mode == 'shared list' || mode == 'shared repeated') {
          history.patchHistoryExdata(37, row.exercises);
        }
        if (mode == 'shared row') all().sdbdatas[0] = row;
        loading = false;
        await t.pumpWidget(app(history)); await frames();
        nav.currentState!.push(route(const Text('history index'))); await frames();
        nav.currentState!.push(route(FriendHistory(sdbdata:row))); await frames();
        final parent = routes.stack.last;
        await tap('수정');
        if (mode == 'parent first') {
          final list = t.widget<ReorderableListView>(find.byType(ReorderableListView));
          list.onReorderItem!(0,1); await frames();
          await tap('완료'); expect(methods,['PATCH']);
          await tap('수정');
        }
        await t.tap(find.byIcon(Icons.settings).first); await frames();
        final editor = routes.stack.last;
        final selected = t.widget<StaticsExerciseDetails>(find.byType(StaticsExerciseDetails)).exercise;
        if (c.save) {await t.tap(find.byType(Checkbox)); await frames();}
        if (mode.startsWith('edit first') || mode == 'prior ambiguous') {
          await t.enterText(find.byType(TextField).first,'49'); await frames();
          await tap('운동 수정 하기'); expect(methods,['PATCH']);
        }
        final prior = methods.length;
        if (mode == 'missing origin') mine().sdbdatas.clear();
        if (mode == 'refreshed' || mode == 'unrelated only' || mode == 'stale partial') {
          loading = true;
          seed = [mode == 'unrelated only' ? record(10,id:52)
              : mode == 'stale partial' ? fixture(one:true) : record(66)];
          await history.getdata(); await history.getHistorydataAll();
          loading = false; await frames();
        }
        final beforeOwn = contents(mine()), beforeAll = contents(all());
        final button = c.save ? '운동 수정 하기' : '운동 삭제';
        holdCredential = mode == 'credential switch';
        await tap(button);
        if (mode == 'credential switch') {
          account.cancel((epoch:account.epoch,generation:1)); credential.complete();
          await frames();
        }
        if (['missing origin','unrelated only','stale partial','disagree','ambiguous repeated',
            'duplicate row','secondary sibling','credential switch'].contains(mode)) {
          expect(methods,isEmpty); expect(contents(mine()),beforeOwn);
          expect(contents(all()),beforeAll); expect(editor.isCurrent,true); expect(toasts,isEmpty);
        } else {
          if (prior == 1) {
            expect(methods.length,1); await tap(button); expect(methods.length,1);
            if (mode == 'edit first covered') {
              nav.currentState!.push(route(const Text('other'))); await frames();
            }
            if (mode == 'edit first disposed') {
              nav.currentState!.pop(); await frames();
            }
            pending[0].complete(reply(mode == 'prior ambiguous' ? {'user_email':'other'} : answer));
            await frames();
          }
          if (mode == 'prior ambiguous') {
            expect(methods,['PATCH']); expect(contents(mine()),beforeOwn);
            expect(contents(all()),beforeAll); expect(toasts,isEmpty);
          } else {
            final desiredMethod = c.last ? 'DELETE' : 'PATCH';
            expect(methods.skip(prior),[desiredMethod]);
            if (mode == 'double') {await tap(button); expect(methods,[desiredMethod]);}
            if (c.last) {
              expect(mine().sdbdatas,isEmpty); expect(all().sdbdatas,isEmpty);
            } else {
              final sent = bodies[prior] as List;
              expect(sent,hasLength(1));
              final surviving = mode == 'parent first' ? 'f1'
                  : ['distinct same name','shared repeated'].contains(mode) ? 'f1' : 'f2';
              expect(sent.single['name'],surviving);
              expect(sent.single['sets'][0]['weight'], mode == 'parent first' ? 10 : 17);
              expect(contents(mine()),[sent]);
              if (mode == 'reordered') {
                expect(contents(all()).single.single['name'], 'f2');
                expect(contents(all()).single.single['goal'], 70);
              } else if (mode == 'missing secondary') {
                expect(all().sdbdatas,isEmpty);
              } else {
                expect(contents(all()),[sent]);
              }
              if (mode == 'shared repeated') expect(identical(row.exercises.single,selected),false);
            }

            if (mode == 'covered' || mode == 'root cover') {
              root.currentState!.push(route(const Text('overlay'))); await frames();
            }
            if (mode == 'hidden tab') {tab.value=1; await frames();}
            if (mode == 'disposed') {nav.currentState!.pop(); await frames();}
            if (mode == 'draft changed') {await t.enterText(find.byType(TextField).first,'29'); await frames();}
            if (mode == 'new epoch') account.cancel((epoch:account.epoch,generation:1));
            if (mode == 'account switch') users.setUserdata(User.fromJson({...userJson,'email':'next@fixture.invalid'}));
            if (mode == 'provider swap') {await t.pumpWidget(app(replacement)); await frames();}
            final later = mode.startsWith('delete first') || mode == 'later edited base';
            if (later) {
              nav.currentState!.pop(); await frames();
              if (mode == 'delete first parent') {
                await tap('완료');
              } else {
                await t.tap(find.byIcon(Icons.settings).first); await frames();
                await t.enterText(find.byType(TextField).first,'75'); await frames();
                await tap('운동 수정 하기');
              }
              expect(methods,['PATCH']);
              if (mode == 'later edited base') row.exercises.single.sets.first.weight=88;
            }
            final routeBefore = [...routes.stack], rootBefore = [...rootRoutes.stack];
            pending[prior].complete(switch(mode) {
              'empty' => reply({}), 'foreign owner' => reply({'id':37,'user_email':'foreign'}),
              'foreign id' => reply({'id':41,'user_email':email}),
              'malformed' => http.Response('{',200), 'non-200' => http.Response('{}',503),
              _ => reply(answer),
            });
            await frames();
            if (later && mode != 'later edited base') {
              expect(methods,['PATCH','PATCH']);
              expect(bodies[1].length,1); expect(bodies[1].single['name'],'f2');
              expect(bodies[1].single['sets'][0]['weight'],mode == 'delete first parent' ? 17 : 75);
              expect(toasts,isEmpty);
              pending[1].complete(reply(answer)); await frames();
              expect(contents(mine()),[bodies[1]]); expect(contents(all()),[bodies[1]]);
            } else if (mode == 'later edited base') {
              expect(methods,['PATCH']); expect(toasts,isEmpty);
              expect(row.exercises.single.sets.first.weight,88);
            } else if (['empty','foreign owner','foreign id','malformed','non-200','root cover',
                'hidden tab','provider swap','account switch','new epoch','draft changed','covered',
                'disposed','edit first covered','edit first disposed'].contains(mode)) {
              expect(routes.stack,routeBefore); expect(rootRoutes.stack,rootBefore);
              expect(toasts, mode == 'empty' ? ['입력을 확인해주세요'] : isEmpty);
              expect(errors, mode == 'malformed' ? [isA<FormatException>()]
                  : mode == 'non-200' ? [isA<Exception>()] : isEmpty);
            } else {
              expect(routes.stack, c.last ? [routeBefore.first] : routeBefore.where((r) => r != editor).toList());
              if (!c.last) expect(routes.stack.last,parent);
              expect(toasts,['수정 완료']); expect(errors,isEmpty);
            }
            if (!later) expect(methods.length,prior+1);
          }
        }
        expect(t.takeException(),isNull);
        await t.pumpWidget(const SizedBox()); await frames();
      }, () => client);
    });
  }
}
