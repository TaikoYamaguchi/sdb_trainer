import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/pages/feed/feedEdit.dart';
import 'fixtures/synthetic_profile.dart';
class FixtureUsers extends UserdataProvider {
  @override
  get userFriendsAll => UserList.fromJson([userJson]);
}
void main(){
  testWidgets('a feed editor that was popped prevents its next write during reverse transition',(tester) async {
    tester.view.physicalSize=const Size(1200,2000);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),(c) async => {'state':'active','generation':1,'email':email,'token':'fixture-only'});
    final entry=SDBdata.fromJson({'id':7,'user_email':email,'exercises':[],'date':'2026-12-07','new_record':0,'workout_time':12,'like':[],'image':['http://127.0.0.1/fixture.jpg'],'comment':'old text','nickname':'prior','comment_length':0,'isVisible':true});
    final users=FixtureUsers()..setUserdata(User.fromJson(userJson));
    final writes=<String>[];
    final first=Completer<http.Response>();
    final nav=GlobalKey<NavigatorState>();
    await http.runWithClient(() async {
      await tester.pumpWidget(MultiProvider(providers:[
        ChangeNotifierProvider<UserdataProvider>.value(value:users),
        ChangeNotifierProvider<HistorydataProvider>(create:(_)=>HistorydataProvider()),
        ChangeNotifierProvider<PopProvider>(create:(_)=>PopProvider()),
        ChangeNotifierProvider<TempImgStorage>(create:(_)=>TempImgStorage()),
      ],child:MaterialApp(navigatorKey:nav,home:const Scaffold(body:Text('prior screen')))));
      nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=>FeedEdit(sdbdata:entry)));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(entry.image!.length,1);
      tester.widget<FloatingActionButton>(find.byType(FloatingActionButton)).onPressed!();
      await tester.pump();
      expect(writes,['PUT']);
      nav.currentState!.pop();
      await tester.pump();
      first.complete(http.Response(jsonEncode({'id':7,'image':[]}),200));
      await tester.pump();
      expect(writes,['PUT']);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    },()=>MockClient((r) async {
      writes.add(r.method);
      if (r.method=='PUT' && jsonDecode(r.body)['image'].isEmpty) return first.future;
      return http.Response('{}',422);
    }));
  });
}
