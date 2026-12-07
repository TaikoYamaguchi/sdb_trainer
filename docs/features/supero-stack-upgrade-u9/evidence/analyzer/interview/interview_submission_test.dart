import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/profile/interview.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/interviewdata.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

import 'fixtures/synthetic_profile.dart';

class _Theme extends ThemeProvider {
  @override
  double get userFontSize => 0.8;
}

class _Navigation extends NavigatorObserver {
  final stack = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.remove(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.remove(route);
  }
}

void main() {
  const control = bool.fromEnvironment('INTERVIEW_CONTROL');
  const requiredCases = ['active', 'empty object', 'covered', 'disposed'];
  const additionalCases = [
    'dismissed',
    'changed title',
    'changed content',
    'changed tags',
    'edit undo',
    'reopened identical',
    'new editor',
    'stale before POST reply',
    'stale during refresh',
    'detached before POST reply',
    'detached during refresh',
    'empty input',
    'HTTP failure',
    'malformed JSON',
    'wrong JSON type',
    'refresh error',
    'overlapping submits',
    'replace before submit',
    'dispose displaced provider before submit',
    'replace after submit',
  ];
  for (final scenario in [...requiredCases, if (!control) ...additionalCases]) {
    testWidgets('interview submission / $scenario', (tester) async {
      tester.view.physicalSize = const Size(1100, 1700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final navigation = _Navigation();
      final key = GlobalKey<NavigatorState>();
      final provider = InterviewdataProvider();
      final users = UserdataProvider()..setUserdata(User.fromJson(userJson));
      final errors = <Object>[];
      final toasts = <Object?>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      const toastChannel = MethodChannel('PonnamKarthik/fluttertoast');
      messenger.setMockMethodCallHandler(toastChannel, (call) async {
        toasts.add(call.arguments);
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(toastChannel, null));

      final posts = <Map<String, dynamic>>[];
      final replies = <Completer<http.Response>>[];
      final reads = <Completer<http.Response>>[];
      final requests = <String>[];
      final client = MockClient((request) async {
        if (request.url.host != '127.0.0.1')
          throw StateError('Unexpected host');
        requests.add('${request.method} ${request.url.path}');
        switch (requests.last) {
          case 'POST /api/interviewcreate':
            posts.add(jsonDecode(request.body) as Map<String, dynamic>);
            replies.add(Completer<http.Response>());
            return replies.last.future;
          case 'GET /api/interview':
            reads.add(Completer<http.Response>());
            return reads.last.future;
          default:
            throw StateError('Unexpected request ${requests.last}');
        }
      });

      Future<void> animate() async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
      }

      Future<Route<dynamic>> openEditor() async {
        await tester.tap(find.byIcon(Icons.open_in_new));
        await animate();
        expect(navigation.stack.last, isA<ModalBottomSheetRoute<void>>());
        return navigation.stack.last;
      }

      Future<void> edit(int field, String text) async {
        await tester.enterText(find.byType(TextFormField).at(field), text);
        await tester.pump();
      }

      Future<void> submit() async {
        // Run the real gesture in a child zone to observe the repository's
        // existing unhandled asynchronous errors under controlled bad replies.
        await runZonedGuarded(
          () => tester.tap(find.text('제안하기')),
          (error, stack) => errors.add(error),
        );
        await tester.pump();
      }

      void changeSession() {
        final sessions = AccountSessions.platform;
        sessions.cancel((epoch: sessions.epoch, generation: 1));
      }

      final replacementUsers = UserdataProvider()
        ..setUserdata(
          User.fromJson({
            ...userJson,
            'email': 'next@example.invalid',
            'nickname': 'next',
          }),
        );
      Widget app(InterviewdataProvider current, {bool replacedUser = false}) =>
          MultiProvider(
            providers: [
              ChangeNotifierProvider<InterviewdataProvider>.value(
                value: current,
              ),
              ChangeNotifierProvider<UserdataProvider>.value(
                value: replacedUser ? replacementUsers : users,
              ),
              ChangeNotifierProvider<ThemeProvider>(create: (_) => _Theme()),
              ChangeNotifierProvider<HistorydataProvider>(
                create: (_) => HistorydataProvider(),
              ),
            ],
            child: MaterialApp(
              key: const ValueKey('app'),
              navigatorKey: key,
              navigatorObservers: [navigation],
              home: const SizedBox(),
            ),
          );

      await http.runWithClient(() async {
        provider.getInterviewdataFirst();
        await tester.idle();
        reads.single.complete(http.Response('[]', 200));
        await tester.idle();
        final originalList = provider.interviewdataAll;
        expect(originalList.interviewDatas, isEmpty);
        reads.clear();
        requests.clear();
        await tester.pumpWidget(app(provider));
        final nav = key.currentState!;
        final source = MaterialPageRoute<void>(
          builder: (_) => const Interview(),
        );
        nav.push(source);
        await animate();
        final sheet = await openEditor();
        final fields = tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .map((field) => field.controller!)
            .toList();
        if (scenario != 'empty input') await edit(0, 'title');
        await edit(1, 'content');
        await tester.tap(find.text('질문'));
        await tester.pump();
        final replacement = InterviewdataProvider();
        final replaceBefore =
            scenario == 'replace before submit' ||
            scenario == 'dispose displaced provider before submit';
        final replaceAfter = scenario == 'replace after submit';
        Future<void> replacePresentingProvider() async {
          replacement.addTag('기타');
          await tester.pumpWidget(app(replacement, replacedUser: true));
          await animate();
        }

        if (replaceBefore) {
          await replacePresentingProvider();
          if (scenario == 'dispose displaced provider before submit')
            provider.dispose();
          await tester.tap(find.text('버그'));
          await tester.pump();
          expect(replacement.selectedTags, ['기타', '버그']);
          expect(provider.selectedTags, ['질문']);
        }
        await submit();
        if (scenario == 'empty input') {
          expect(posts, isEmpty);
          expect(reads, isEmpty);
          expect(navigation.stack.last, same(sheet));
          expect(provider.selectedTags, ['질문']);
          expect(toasts.single.toString(), contains('제목과 내용을 확인 부탁드려요!'));
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 3));
          return;
        }
        final payload = {
          'user_email': replaceBefore ? 'next@example.invalid' : email,
          'user_nickname': replaceBefore ? 'next' : 'prior',
          'title': 'title',
          'content': 'content',
          'tags': replaceBefore ? ['기타', '버그'] : ['질문'],
        };
        expect(posts, [payload]);
        expect(reads, isEmpty);

        Route<dynamic>? foreground;
        if (['covered', 'new editor'].contains(scenario)) {
          foreground = MaterialPageRoute<void>(
            builder: (_) => scenario == 'new editor'
                ? const Interview()
                : const Text('foreground'),
          );
          nav.push(foreground);
          await animate();
          if (scenario == 'new editor') {
            foreground = await openEditor();
            await edit(0, 'new title');
            await edit(1, 'new content');
            await tester.tap(find.text('기타'));
            await tester.pump();
          }
        }
        if ([
          'disposed',
          'dismissed',
          'reopened identical',
        ].contains(scenario)) {
          nav.pop();
          await animate();
          if (scenario == 'disposed') {
            nav.pop();
            await animate();
            expect(find.byType(Interview, skipOffstage: false), findsNothing);
          }
          if (scenario == 'reopened identical') {
            foreground = await openEditor();
            expect(foreground, isNot(same(sheet)));
          }
        }
        if (scenario == 'changed title' || scenario == 'edit undo') {
          await edit(0, 'new title');
          if (scenario == 'edit undo') await edit(0, 'title');
        }
        if (scenario == 'changed content') await edit(1, 'new content');
        if (scenario == 'changed tags') {
          await tester.tap(find.text('기타'));
          await tester.pump();
        }
        if (scenario == 'overlapping submits') await submit();
        if (scenario == 'stale before POST reply') changeSession();
        if (replaceAfter) await replacePresentingProvider();
        Future<void> detach() async {
          await tester.pumpWidget(app(replacement));
          await tester.pump();
          provider.dispose();
        }

        if (scenario == 'detached before POST reply') await detach();
        final priorStack = [...navigation.stack];
        final response = switch (scenario) {
          'HTTP failure' => http.Response('{}', 503),
          'malformed JSON' => http.Response('{', 200),
          'wrong JSON type' => http.Response('[]', 200),
          'empty object' => http.Response('{}', 200),
          _ => http.Response('{"id":7}', 200),
        };
        replies.first.complete(response);
        await animate();

        final failed = [
          'HTTP failure',
          'malformed JSON',
          'wrong JSON type',
        ].contains(scenario);
        final ineligible = [
          'stale before POST reply',
          'detached before POST reply',
        ].contains(scenario);
        expect(reads.length, failed || ineligible ? 0 : 1);
        if (failed) {
          expect(errors.single, switch (scenario) {
            'HTTP failure' => isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains('Failed to load post'),
            ),
            'malformed JSON' => isA<FormatException>(),
            _ => isA<TypeError>(),
          });
        } else if (control && scenario == 'disposed') {
          expect(errors.single.toString(), contains('unmounted'));
        } else {
          expect(errors, isEmpty);
        }
        final clears = [
          'active',
          'empty object',
          'covered',
          'stale during refresh',
          'detached during refresh',
          'refresh error',
        ].contains(scenario);
        if (clears || replaceBefore) {
          expect(fields.map((c) => c.text), ['', '']);
          expect(
            (replaceBefore ? replacement : provider).selectedTags,
            isEmpty,
          );
          if (replaceBefore) expect(provider.selectedTags, ['질문']);
          final dismissed = control && scenario == 'covered'
              ? foreground!
              : sheet;
          expect(
            navigation.stack,
            priorStack.where((route) => route != dismissed).toList(),
          );
        } else {
          expect(navigation.stack, priorStack);
          expect(fields.map((c) => c.text), [
            scenario == 'changed title' ? 'new title' : 'title',
            scenario == 'changed content' ? 'new content' : 'content',
          ]);
          expect(provider.selectedTags, [
            '질문',
            if (['new editor', 'changed tags'].contains(scenario)) '기타',
          ]);
        }
        if (foreground != null && !(control && scenario == 'covered')) {
          expect(navigation.stack.last, same(foreground));
          if (scenario == 'new editor') {
            expect(
              tester
                  .widgetList<TextFormField>(find.byType(TextFormField))
                  .map((field) => field.controller!.text),
              ['new title', 'new content'],
            );
          }
        }
        if (scenario == 'stale during refresh') changeSession();
        if (scenario == 'detached during refresh') await detach();
        if (reads.isNotEmpty) {
          reads.first.complete(
            http.Response(
              jsonEncode(
                scenario == 'active'
                    ? [
                        {
                          'id': 7,
                          'user_email': email,
                          'user_nickname': 'prior',
                          'progress': 'open',
                          'title': 'published interview',
                          'content': 'content',
                          'like': [],
                          'date': '2026-12-07',
                          'tags': ['질문'],
                        },
                      ]
                    : [],
              ),
              scenario == 'refresh error' ? 500 : 200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            ),
          );
          await animate();
          final discard = [
            'stale during refresh',
            'detached during refresh',
            'refresh error',
          ].contains(scenario);
          expect(
            identical(provider.interviewdataAll, originalList),
            discard || replaceBefore,
          );
          if (scenario == 'active')
            expect(find.text('published interview'), findsOneWidget);
          if (scenario == 'refresh error') {
            expect(errors.single.toString(), contains('Failed to load post'));
          }
        }
        if (scenario == 'overlapping submits') {
          replies.last.complete(http.Response('{}', 200));
          await animate();
          expect(reads, hasLength(2));
          expect(navigation.stack.last, same(source));
          expect(fields.map((c) => c.text), ['', '']);
          expect(provider.selectedTags, isEmpty);
          reads.last.complete(http.Response('[]', 200));
          await animate();
        }
        expect(requests, [
          'POST /api/interviewcreate',
          if (scenario == 'overlapping submits') 'POST /api/interviewcreate',
          if (!failed && !ineligible) 'GET /api/interview',
          if (scenario == 'overlapping submits') 'GET /api/interview',
        ]);
        expect(posts, [
          payload,
          if (scenario == 'overlapping submits') payload,
        ]);
        if (replaceBefore) {
          expect(replacement.interviewdataAll.interviewDatas, isEmpty);
        } else {
          expect(replacement.interviewdataAll, isNull);
        }
        if (replaceAfter) expect(replacement.selectedTags, ['기타']);
        expect(tester.takeException(), isNull);
        expect(
          errors.length,
          failed ||
                  scenario == 'refresh error' ||
                  (control && scenario == 'disposed')
              ? 1
              : 0,
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      }, () => client);
    });
  }
}
