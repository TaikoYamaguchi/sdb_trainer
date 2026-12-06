
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/utils/util.dart';

import 'profile_image_lifetime_test.dart' show HeldPicker;

void main() {
  testWidgets(
    'a session read failure gives feedback before opening the gallery',
    (tester) async {
      final login = LoginPageProvider();
      final user = UserdataProvider();
      final picker = HeldPicker();
      final original = ImagePickerPlatform.instance;
      ImagePickerPlatform.instance = picker;
      addTearDown(() => ImagePickerPlatform.instance = original);
      final ops = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (c) async {
          ops.add(c.method);
          throw PlatformException(code: 'RETRY_IO');
        },
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: login),
            ChangeNotifierProvider.value(value: user),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (c) {
                return Scaffold(
                  body: TextButton(
                    onPressed: () => displayPhotoDialog(c),
                    child: const Text('pick'),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('pick'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('갤러리'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(ops, ['sessionSnapshot']);
      expect(picker.invoked, isFalse);
      expect(tester.takeException(), isNull);
      expect(find.text('사진을 가져올 수 없습니다.'), findsOneWidget);
    },
  );
}
