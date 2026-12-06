import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:sdb_trainer/pages/feed/photo_editer.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
class HeldCamera extends ImagePickerPlatform {
  final result=Completer<XFile?>();
  @override
  Future<XFile?> getImageFromSource({required ImageSource source,ImagePickerOptions options=const ImagePickerOptions()}) => result.future;
}
void main(){
  testWidgets('late camera cancellation while photo editor closes preserves its parent route',(tester) async {
    tester.view.physicalSize=const Size(1500,2000);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.reset);
    final errors=FlutterError.onError;
    FlutterError.onError=(details) {
      if(details.exceptionAsString().startsWith('A RenderFlex overflowed by 18 pixels on the right.')) return;
      errors?.call(details);
    };
    addTearDown(()=>FlutterError.onError=errors);
    final old=ImagePickerPlatform.instance;
    final camera=HeldCamera();
    ImagePickerPlatform.instance=camera;
    addTearDown(()=>ImagePickerPlatform.instance=old);
    final nav=GlobalKey<NavigatorState>();
    final entry=SDBdata.fromJson({'id':7,'user_email':'fixture@example.invalid','exercises':[],'date':'2026-12-07','new_record':0,'workout_time':12,'like':[],'image':[],'comment':'','nickname':'fixture','comment_length':0,'isVisible':true});
    await tester.pumpWidget(ChangeNotifierProvider(create:(_)=>TempImgStorage(),child:MaterialApp(navigatorKey:nav,home:const Scaffold(body:Text('root fixture')))));
    nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=> const Scaffold(body:Text('editor fixture'))));
    await tester.pumpAndSettle();
    nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=> PhotoEditor(sdbdata:entry,imageSource:ImageSource.camera)));
    await tester.pumpAndSettle();
    nav.currentState!.pop();
    await tester.pump();
    camera.result.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('root fixture'),findsNothing);
    expect(find.text('editor fixture'),findsOneWidget);
  });
}
