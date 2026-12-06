import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/providers/historydata.dart';
void main(){
 testWidgets('runtime result supplied by getdata to the production typed Future.value wrapper',(tester)async{
   tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),(c)async=>'prior@example.invalid');
   final provider=HistorydataProvider();
   await http.runWithClient(()async{
     final dynamic op=provider.getdata();
     final dynamic list=provider.getHistorydataAll();
     print('getdata runtime ${op.runtimeType}, getHistorydataAll runtime ${list.runtimeType}');
     Object? cause;
     try{Future<bool?>.value(op);}catch(e){cause=e;}
     print('getdata Future<bool?>.value cause: $cause');
     expect(cause,isA<TypeError>());
     await tester.pump();
     expect(await op,true);expect(await list,true);
   },()=>MockClient((r)async=>http.Response('[]',200)));
 });
}
