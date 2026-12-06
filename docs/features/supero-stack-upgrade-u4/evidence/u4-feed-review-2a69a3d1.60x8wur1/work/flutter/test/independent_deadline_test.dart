import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/repository/comment_repository.dart';
import 'package:sdb_trainer/repository/famous_repository.dart';
import 'package:sdb_trainer/repository/history_repository.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';

void main() {
 testWidgets('20 second query/write deadlines settle across user journeys without repeat mutations',(tester) async {
   const email='fixture@example.invalid';
   final hang=Completer<http.Response>();
   final requests=<String>[];
   final history=HistorydataProvider();
   await http.runWithClient(() async{
     final writes=[
       CommentCreate(history_id:1,reply_id:0,writer_email:email,writer_nickname:'fixture',content:'review').postComment(),
       HistoryLike(history_id:1,user_email:email,status:'append',disorlike:'like').patchHistoryLike(),
       HistoryCommentEdit(history_id:1,user_email:email,comment:'review').patchHistoryComment(),
       ProgramPost(user_email:email,type:0,image:'',routinedata:Routinedatas(name:'review',mode:1,exercises:[],routine_time:''),level:0,category:[]).postProgram(),
     ];
     final results=[for (final op in writes) op.then((_)=>'ack',onError:(Object e)=> e is TimeoutException ? 'timeout' : 'other')];
     final feed=history.getHistorydataAll() as Future;
     final comments=history.getCommentAll() as Future;
     await tester.pump();
     await tester.pump(const Duration(seconds:19));
     expect(requests.length,6);
     await tester.pump(const Duration(seconds:1));
     expect(await Future.wait(results),['timeout','timeout','timeout','timeout']);
     expect(await feed,false);expect(await comments,false);
     expect(requests.length,6);
   },()=>MockClient((r) {
     requests.add('${r.method} ${r.url.path}');
     return hang.future;
   }));
   history.dispose();
 });
}
