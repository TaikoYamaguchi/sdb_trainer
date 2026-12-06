import 'dart:convert';
import 'dart:io' show File;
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
  @override get userFriendsAll => UserList.fromJson([userJson]);
}
void main(){
 testWidgets('saved feed reports failed refresh and a retry performs only reads for the same athlete',(tester)async{
  tester.view.physicalSize=const Size(1200,2000);tester.view.devicePixelRatio=1;addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),(c) async {
    if(c.method=='read')return email;
    return {'state':'active','generation':1,'email':email,'token':'fixture-only'};
  });
  final entry=SDBdata.fromJson({'id':7,'user_email':email,'exercises':[],'date':'2026-12-07','new_record':0,'workout_time':12,'like':[],'image':[],'comment':'old text','nickname':'prior','comment_length':0,'isVisible':true});
  final users=FixtureUsers()..setUserdata(User.fromJson(userJson));
  final history=HistorydataProvider(), nav=GlobalKey<NavigatorState>();
  final calls=<String>[];var personalReads=0;
  await http.runWithClient(() async {
    await tester.pumpWidget(MultiProvider(providers:[
      ChangeNotifierProvider<UserdataProvider>.value(value:users),
      ChangeNotifierProvider<HistorydataProvider>.value(value:history),
      ChangeNotifierProvider<PopProvider>(create:(_)=>PopProvider()),
      ChangeNotifierProvider<TempImgStorage>(create:(_)=>TempImgStorage()),
    ],child:MaterialApp(navigatorKey:nav,home:const Scaffold(body:Text('fixture original screen')))));
    nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=>FeedEdit(sdbdata:entry)));await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first,'saved');
    tester.widget<FloatingActionButton>(find.byType(FloatingActionButton)).onPressed!();
    await tester.pumpAndSettle();
    print('FEED CALLS '+calls.toString()); print('FEED TEXT '+tester.widgetList<Text>(find.byType(Text)).map((v)=>v.data??'').where((v)=>v.isNotEmpty).toList().toString());
    expect(find.text('fixture original screen'),findsOneWidget);
    expect(find.text('저장되었습니다. 피드를 불러올 수 없습니다.'),findsOneWidget);
    expect(history.historydata,isNull);
    expect(calls.first,'PATCH /api/history/comment/edit');
    expect(calls.length,3);
    final action=tester.widget<SnackBarAction>(find.byType(SnackBarAction));expect(action.label,'다시 불러오기');
    action.onPressed();
    await tester.pumpAndSettle();
    expect(history.historydata.sdbdatas.single.comment,'saved');
    expect(calls.where((e)=>e=='PATCH /api/history/comment/edit').length,1);
    expect(calls.where((e)=>e=='GET /api/history/$email').length,2);
    expect(calls.where((e)=>e=='GET /api/history').length,2);
    expect(calls.length,5);
    File('../../feed-requests.json').writeAsStringSync(jsonEncode({'fixture_email':email,'requests':calls}));
  },()=>MockClient((r)async{
    if(r.url.host!='127.0.0.1')throw StateError('unexpected host');
    calls.add('${r.method} ${r.url.path}');
    if(r.method=='PATCH'){
      if(jsonDecode(r.body)['comment']!='saved')throw StateError('unexpected edit');
      return http.Response(jsonEncode({'id':7,'comment':'saved'}),200);
    }
    if(r.url.path=='/api/history/$email' && ++personalReads==1)return http.Response('{}',503);
    return http.Response(jsonEncode([{...entry.toJson(),'comment':'saved'}]),200);
  }));
 });
}
