import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/famous.dart';
void main() {
 testWidgets('personal history and programs report failed reads at 20 seconds and recover on retry',(tester) async {
   const email='athlete@example.invalid';
   tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),(c) async=>email);
   final held=Completer<http.Response>();final paths=<String>[];final outcomes=<bool>[];
   final history=HistorydataProvider(),programs=FamousdataProvider();
   await http.runWithClient(()async{
     final reads=[for(final f in [history.getdata(),programs.getdata()]) (f as Future).then((v){outcomes.add(v as bool);})];
     await tester.pump(); await tester.pump(const Duration(seconds:19));
     expect(outcomes,isEmpty);
     await tester.pump(const Duration(seconds:1));await Future.wait(reads);
     expect(outcomes,[false,false]);
     expect(paths.toSet(),{'/api/famous','/api/history/$email'});
     final second=[history.getdata() as Future,programs.getdata() as Future];
     await tester.pump();expect(await Future.wait(second),[true,true]);
     expect(paths.length,4);
     held.complete(http.Response('{}',503));await tester.pump();expect(outcomes.length,2);
   },()=>MockClient((r){
     paths.add(r.url.path);
     return paths.length<=2 ? held.future: Future.value(http.Response('[]',200));
   }));
 });
}
