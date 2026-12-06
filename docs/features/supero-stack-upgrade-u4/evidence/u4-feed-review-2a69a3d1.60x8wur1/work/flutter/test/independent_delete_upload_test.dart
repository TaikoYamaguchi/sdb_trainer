import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:dio/dio.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/repository/famous_repository.dart';
import 'package:sdb_trainer/src/utils/account_upload.dart';

void main() {
  test('an absent poster file is a predispatch rejection',() async {
    final op=FamousImageEdit(famous_id:71,file:'test/absent-synthetic-poster.png',
      owner:(generation:3,state:'active',email:'a@example.invalid',token:'fixture'),
      cancellation:CancelToken());
    await expectLater(op.patchFamousImage(),throwsA(isA<WriteRejected>()));
  });
  testWidgets('duplicate delete captures one bearer; invalidation during the next snapshot avoids dispatch',(tester) async {
    const email='a@example.invalid';
    final owner={'state':'active','email':email,'token':'fixture-current','generation':3};
    final held=Completer<Map<String,Object>>();
    var stall=false;
    final calls=<String>[];
    final methods=<String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),(call) async {
      methods.add(call.method);
      if(call.method=='read') return 'unexpected-handed-off-bearer';
      if(stall) return held.future;
      return owner;
    });
    final provider=HistorydataProvider();
    const id=3;
    final entry=Comment(id:id,history_id:2,reply_id:0,writer_email:email,writer_nickname:'runner',content:'text');
    await http.runWithClient(() async {
      final x=provider.deleteConfirmedComment(entry);
      final y=provider.deleteConfirmedComment(entry);
      await expectLater(Future.wait([x,y]),throwsException);
      expect(calls,['Bearer fixture-current']);
      stall=true;
      final old=provider.deleteConfirmedComment(entry);
      await tester.pump();
      final newer=AccountSessions.platform.begin();
      held.complete(owner);
      await tester.pump();
      await old; await newer;
      expect(calls,['Bearer fixture-current']);
      expect(methods.contains('read'),isFalse);
    },()=>MockClient((r) async {
      calls.add(r.headers['authorization']!);
      return http.Response('{}',403);
    }));
    provider.dispose();
  });
}
