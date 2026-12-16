import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/login/login.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/userdata.dart';

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _record = '_supero_account_v1';
const _email = 'sdb_email';
const _token = 'sdb_token';
const _settings = {
  'sdb_theme': 'dark',
  'sdb_HomeExList': '["fixture"]',
  'sdb_isStart': 'true',
  'sdb_initialRindex': '3',
};
const _pair = {_email: 'fixture@example.invalid', _token: 'generated'};
const _revoked = '{"generation":2,"state":"revoked"}';

void main() {
  testWidgets('cold login shows retry until both legacy values are gone', (
    tester,
  ) async {
    final data = {..._settings, ..._pair, _record: _revoked};
    var blocked = true;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (
      call,
    ) async {
      final key = call.arguments['key'] as String;
      if (call.method == 'read') return data[key];
      if (call.method != 'delete') fail('Unexpected storage method');
      if (!blocked || key != _token) data.remove(key);
      return null;
    });
    final login = LoginPageProvider()..change(true);
    final user = UserdataProvider()..setUserdata(_pair[_email]);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: login),
          ChangeNotifierProvider.value(value: user),
        ],
        child: const MaterialApp(home: LoginPage(isUpdateNeeded: false)),
      ),
    );
    await tester.pumpAndSettle();
    final retry = find.text('계정 복원 다시 시도');
    expect(login.isLogin, isFalse);
    expect(user.userdata, isNull);
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsOneWidget);
    expect(data.containsKey(_token), isTrue);
    blocked = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);
    expect(login.isLogin, isFalse);
    expect(data.keys, unorderedEquals([..._settings.keys, _record]));
    expect(data[_record], _revoked);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
