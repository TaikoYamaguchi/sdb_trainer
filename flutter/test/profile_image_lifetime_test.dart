import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/util.dart';

class HeldPicker extends ImagePickerPlatform {
  final pending = Completer<XFile?>();
  var invoked = false;
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) {
    expect(options.imageQuality, 30);
    invoked = true;
    return pending.future;
  }
}

void main() {
  testWidgets(
    'a selection from a signed-out account cannot read another account or upload',
    (tester) async {
      final platform = ImagePickerPlatform.instance;
      final picker = HeldPicker();
      ImagePickerPlatform.instance = picker;
      addTearDown(() => ImagePickerPlatform.instance = platform);
      const channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      final stopBeforeCredentialRead = Completer<String?>();
      Map<String, Object?> native = {
        'state': 'active',
        'generation': 1,
        'email': 'prior@example.invalid',
        'token': 'prior-synthetic',
      };
      final pickerReads = <String?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        c,
      ) async {
        if (c.method == 'read' && c.arguments['key'] == 'sdb_token') {
          pickerReads.add(native['email'] as String?);
          // Stop before reading a bearer, touching a file or constructing a request.
          return stopBeforeCredentialRead.future;
        }
        if (c.method == 'revokeSession') {
          native = {'state': 'revoked', 'generation': 2};
        }
        if (c.method == 'activateSession') {
          native = {
            'state': 'active',
            'generation': 3,
            'email': c.arguments['email'],
            'token': c.arguments['token'],
          };
        }
        return native;
      });
      final login = LoginPageProvider()..change(true);
      final user = UserdataProvider()..setUserdata('prior@example.invalid');
      late BuildContext owner;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: login),
            ChangeNotifierProvider.value(value: user),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (c) {
                owner = c;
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
      await tester.pumpAndSettle();
      expect(picker.invoked, isTrue);
      final closing = userLogOut(owner);
      await tester.pump();
      expect(await closing, isTrue);
      final starting = AccountSessions.platform.begin();
      await tester.pump();
      final attempt = await starting;
      final activating = AccountSessions.platform.activate(
        attempt,
        'replacement@example.invalid',
        'other-synthetic',
      );
      await tester.pump();
      await activating;
      AccountSessions.platform.acknowledge(attempt);
      picker.pending.complete(XFile('unused-synthetic-path'));
      await tester.pump();
      expect(pickerReads, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
