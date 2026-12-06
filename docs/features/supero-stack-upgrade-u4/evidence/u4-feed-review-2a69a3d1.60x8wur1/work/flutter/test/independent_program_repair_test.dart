import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:sdb_trainer/providers/famous.dart';
import 'package:sdb_trainer/pages/exercise/upload_program.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';

class SequencePicker extends ImagePickerPlatform {
  int calls=0;
  @override
  Future<XFile?> getImageFromSource({required ImageSource source,ImagePickerOptions options=const ImagePickerOptions()}) async {
    calls++;
    return XFile(File('test/${calls==1 ? 'original' : 'replacement'}-poster.png').absolute.path);
  }
}
class LoopbackOnly extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final c=super.createHttpClient(context);
    c.findProxy=(uri) {
      if(uri.host!='127.0.0.1') throw StateError('Unexpected host');
      return 'DIRECT';
    };
    return c;
  }
}
void main(){
  testWidgets('one created program accepts only its replacement poster after local media loss',(tester) async {
    tester.view.physicalSize=const Size(1500,2400);tester.view.devicePixelRatio=1;addTearDown(tester.view.reset);
    final picker=SequencePicker(), old=ImagePickerPlatform.instance;
    ImagePickerPlatform.instance=picker;addTearDown(()=>ImagePickerPlatform.instance=old);
    const email='a@example.invalid';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),(c) async=>{'state':'active','email':email,'token':'fixture','generation':3});
    final program=Routinedatas(name:'fixture',mode:1,routine_time:'',exercises:[Program(progress:0,plans:[Plans(exercises:[])])]);
    final nav=GlobalKey<NavigatorState>();
    final programs=FamousdataProvider();
    await HttpOverrides.runWithHttpOverrides(() async {
      await tester.pumpWidget(ChangeNotifierProvider<FamousdataProvider>.value(value:programs,child:MaterialApp(navigatorKey: nav,home:const Scaffold(body:Text('fixture list')))));
      nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=>ProgramUpload(program:program)));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add_photo_alternate));await tester.pumpAndSettle();
      await tester.tap(find.text('촬영'));await tester.pumpAndSettle();
      expect(picker.calls,1);
      await tester.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds:80)); });
      await tester.pump();
      Future<void> submit(String label) async {
        final dynamic callback=tester.widget<TextButton>(find.widgetWithText(TextButton,label)).onPressed;
        await tester.runAsync(()async { await callback(); });
        await tester.pumpAndSettle();
      }
      await submit('운동 등록');
      expect(find.text('이미지 업로드 재시도'),findsOneWidget);
      await tester.tap(find.byType(Image).first);await tester.pumpAndSettle();
      await tester.tap(find.text('촬영'));await tester.pumpAndSettle();
      expect(picker.calls,2);
      await submit('이미지 업로드 재시도');
      expect(find.text('fixture list'),findsOneWidget);
      await tester.pump(const Duration(seconds:5)); await tester.pumpAndSettle();
      expect(find.text('등록되었습니다. 프로그램 목록을 불러올 수 없습니다.'),findsOneWidget);
      expect(programs.famousdata,isNull);
      final action = tester.widget<SnackBarAction>(find.byType(SnackBarAction));
      expect(action.label,'다시 불러오기');
      await tester.runAsync(() async {
        action.onPressed();
        await Future<void>.delayed(const Duration(milliseconds:150));
      });
      await tester.pump();
      expect(programs.famousdata.famouss.single.id,71);
    },LoopbackOnly());
  });
}
