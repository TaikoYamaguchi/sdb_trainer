import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/repository/history_repository.dart';
import 'package:sdb_trainer/src/model/historydata.dart' as model;
import 'package:sdb_trainer/src/utils/account_session.dart';

import 'fixtures/synthetic_profile.dart';
import 'parent_editor_test.dart' show record, reply, answer;

void main() {
  for (final feed in StatisticsHistoryFeed.values) {
    for (final mode in ['during', 'fresh added sibling', 'fresh absence',
        'later confirmed edit', 'unchanged unrelated', 'first load']) {
      if (feed == StatisticsHistoryFeed.own && mode == 'first load') continue;
      testWidgets('read order / ${feed.name} / $mode', (tester) async {
        final provider = HistorydataProvider();
        final epoch = AccountSessions.platform.epoch;
        final store = tester.binding.defaultBinaryMessenger;
        const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
        store.setMockMethodCallHandler(channel, (call) async => email);
        addTearDown(() => store.setMockMethodCallHandler(channel, null));
        final reads = <Completer<http.Response>>[], patches = <Completer<http.Response>>[];
        var seeding = true;
        final client = MockClient((request) async {
          if (request.url.host != '127.0.0.1') throw StateError('Unexpected fixture host');
          if (seeding && request.method == 'GET') return reply([record(10),record(12,id:11)]);
          final pending = Completer<http.Response>();
          if (request.method == 'GET') {
            reads.add(pending);
          } else {
            if (request.method != 'PATCH' || request.url.path != '/api/history/exercises/edit') {
              throw StateError('Unexpected fixture mutation');
            }
            patches.add(pending);
          }
          return pending.future;
        });
        void startRead() {
          switch (feed) {
            case StatisticsHistoryFeed.own: provider.getdata();
            case StatisticsHistoryFeed.all: provider.getHistorydataAll();
            case StatisticsHistoryFeed.change: provider.getHistorydataAllforChange();
            case StatisticsHistoryFeed.friends: provider.getFriendsHistorydata();
            case StatisticsHistoryFeed.profile: provider.getUserEmailHistorydata(email);
          }
        }
        final extra = record(12,id:11);
        await http.runWithClient(() async {
          expect(await provider.getdata(),true);
          if (feed != StatisticsHistoryFeed.own && mode != 'first load') {
            startRead(); await tester.pump();
          }
          seeding=false;
          final model.SDBdata row = provider.historydata.sdbdatas.first;
          final opening = List.of(row.exercises);
          final before = mode != 'during' && mode != 'first load';
          if (before) {startRead(); await tester.pump();}
          final deletion = submitStatisticsDeletion(provider:provider,epoch:epoch,
              email:email,id:37,source:StatisticsHistoryFeed.own,opening:opening,
              original:opening.first,ownsIntent:()=>true);
          await tester.pump(); expect(patches,hasLength(1));
          if (!before) {startRead(); await tester.pump();}
          final older = reads.last;
          patches.single.complete(reply(answer));
          expect(await deletion,StatisticsDeletionResult.partial);
          if (mode.startsWith('fresh')) {
            final updated = record(88);
            final fields = (updated['exercises'] as List);
            fields.removeAt(0);
            fields.first['sets'][0]['weight'] = 77.0;
            fields.add(<String,Object?>{...Map<String,Object?>.from(fields.first as Map),'name':'new sibling'});
            startRead(); await tester.pump();
            reads.last.complete(reply([if(mode != 'fresh absence') updated,extra]));
            await tester.pump();
          }
          if (mode == 'later confirmed edit') {
            final edit = row.exercises.map(copyStatisticsExercise).toList();
            edit.single.sets.single.weight = 71;
            final write = submitStatisticsEdit(provider,epoch,
                HistoryExercisesEdit(history_id:37,user_email:email,exercises:edit));
            await tester.pump(); expect(patches,hasLength(2)); patches.last.complete(reply(answer));
            expect(await write,StatisticsEditResult.applied);
          }
          final old = record(10);
          if (mode == 'first load') old['exercises'][1]['sets'][0]['weight'] = 64.0;
          final unrelated = record(37, id:11);
          older.complete(reply([old,unrelated]));
          await tester.pump();
          final actual = feed.record(provider,37,email);
          if (mode == 'fresh absence') {
            expect(actual,isNull);
          } else {
            expect(actual!.exercises.map((e)=>e.name),
                mode=='fresh added sibling'?['f2','new sibling']:['f2']);
            final weight = switch(mode) {
              'later confirmed edit' => 71, 'fresh added sibling' => 77,
              'first load' => 64, _ => 17,
            };
            expect(actual.exercises.first.sets.single.weight,weight);
          }
          // Changing the profile query invalidates its entire older response.
          final supersededProfile = feed == StatisticsHistoryFeed.profile && mode.startsWith('fresh');
          expect(feed.record(provider,11,email)!.exercises.first.sets.single.weight,
              supersededProfile ? 12 : 37);
          expect(patches.length,mode=='later confirmed edit'?2:1);
          provider.dispose();
        },()=>client);
      });
    }
  }
}
