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
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/src/utils/util.dart';

const mailbox = 'fixture@example.invalid';
const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'shared logout discards a late workout response and closes login',
    (tester) async {
      var revoked = false;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'read') return mailbox;
        if (call.method == 'revokeSession') revoked = true;
        return revoked
            ? {'generation': 2, 'state': 'revoked'}
            : {
                'generation': 1,
                'state': 'active',
                'email': mailbox,
                'token': 'synthetic-accepted',
              };
      });
      final workout = WorkoutdataProvider();
      final login = LoginPageProvider()..change(true);
      final user = UserdataProvider()..setUserdata(mailbox);
      late BuildContext inner;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: login),
            ChangeNotifierProvider.value(value: user),
            ChangeNotifierProvider.value(value: workout),
          ],
          child: Builder(
            builder: (context) {
              inner = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final response = Completer<http.Response>();
      var requested = false;
      http.runWithClient(
        workout.getdata,
        () => MockClient((req) {
          if (req.url.host != '127.0.0.1' || !req.url.path.endsWith(mailbox)) {
            throw StateError('unexpected mock route');
          }
          requested = true;
          return response.future;
        }),
      );
      await tester.pump();
      expect(requested, isTrue);
      final cleared = userLogOut(inner);
      await tester.pump();
      expect(await cleared, isTrue);
      expect(user.userdata, isNull);
      expect(login.isLogin, isFalse);
      response.complete(
        http.Response(
          jsonEncode({'id': 5, 'user_email': mailbox, 'routinedatas': []}),
          200,
        ),
      );
      await tester.pump();
      expect(workout.workoutdata, isNull);
    },
  );
}
