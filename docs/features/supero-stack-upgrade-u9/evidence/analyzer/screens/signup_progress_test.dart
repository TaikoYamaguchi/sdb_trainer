import 'package:flutter/services.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/login/signup.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/userpreference.dart';
import 'package:sdb_trainer/src/model/userdata.dart';

class _SignupUser extends UserdataProvider {
  @override
  final userFriendsAll = UserList(userdatas: []);
}

class _Prefs extends PrefsProvider {
  @override
  void getprefs() {}
}

class _Theme extends ThemeProvider {
  @override
  double get userFontSize => 0.8;
}

void main() {
  for (final selectFemale in [false, true]) {
    testWidgets('signup reaches body settings with selectFemale=$selectFemale', (tester) async {
      tester.view.physicalSize = const Size(960, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      KeyboardVisibilityTesting.setVisibilityForTesting(false);
      final messages = <String>[];
      const toast = MethodChannel('PonnamKarthik/fluttertoast');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(toast, (call) async {
        messages.add(call.arguments['msg'] as String);
        return true;
      });
      final user = _SignupUser()..setUserKakaoEmail('member@example.invalid');
      await tester.pumpWidget(MultiProvider(providers: [
        ChangeNotifierProvider(create: (_) => LoginPageProvider()),
        ChangeNotifierProvider<UserdataProvider>.value(value: user),
        ChangeNotifierProvider<ThemeProvider>(create: (_) => _Theme()),
        ChangeNotifierProvider<PrefsProvider>(create: (_) => _Prefs()),
      ], child: const MaterialApp(home: SignUpPage())));
      await tester.enterText(find.byType(TextFormField).first, 'member');
      await tester.tap(find.text('다음'));
      await tester.pumpAndSettle();
      expect(find.text('성별을 선택해주세요'), findsOneWidget);
      if (selectFemale) {
        await tester.tap(find.text('여성'));
        await tester.pumpAndSettle();
        expect(user.userKakaoGender, isFalse);
      } else {
        expect(user.userKakaoGender, isNull);
      }
      await tester.tap(find.text('다음'));
      await tester.pumpAndSettle();
      expect(find.text('키, 몸무게를 입력해주세요'), findsOneWidget);
      expect(messages.any((text) => text.contains('성별')), isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
