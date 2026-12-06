import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/pages/login/login.dart';

const mailbox = 'fixture@example.invalid';
const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
void main() {
  testWidgets(
    'an accepted exchange after LoginPage disposal cannot activate the account',
    (tester) async {
      final methods = <String>[];
      Map<String, Object> record = {'generation': 0, 'state': 'empty'};
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        methods.add(call.method);
        if (call.method == 'activateSession') {
          record = {
            'generation': 1,
            'state': 'active',
            'email': call.arguments['email'],
            'token': call.arguments['token'],
          };
        }
        return record;
      });
      final login = LoginPageProvider();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: login),
            ChangeNotifierProvider(create: (_) => UserdataProvider()),
          ],
          child: const MaterialApp(home: LoginPage(isUpdateNeeded: false)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('이메일로 로그인 하기'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, mailbox);
      await tester.enterText(find.byType(TextFormField).last, 'synthetic-pass');
      final reply = Completer<http.Response>();
      var requested = false;
      final action = tester
          .widget<TextButton>(find.widgetWithText(TextButton, '로그인'))
          .onPressed!;
      http.runWithClient(
        action,
        () => MockClient((req) async {
          if (req.url.toString() != 'http://127.0.0.1:19127/api/token') {
            throw StateError('unexpected mock route');
          }
          requested = true;
          return reply.future;
        }),
      );
      await tester.pump();
      expect(requested, isTrue);
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      expect(find.byType(LoginPage), findsNothing);
      reply.complete(
        http.Response(jsonEncode({'access_token': 'synthetic-accepted'}), 200),
      );
      await tester.pump();
      expect(methods, isNot(contains('activateSession')));
      expect(record['state'], 'empty');
      expect(login.isLogin, isFalse);
    },
  );
}
