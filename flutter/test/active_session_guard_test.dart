import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/repository/comment_repository.dart';
import 'package:sdb_trainer/src/widgets/active_session_guard.dart';

void main() {
  testWidgets(
    'a refused action rechecks its bearer before closing the active account',
    (tester) async {
      const owner = 'athlete@example.invalid';
      const token = 'fixture-bearer';
      var snapshot = <String, Object?>{
        'state': 'active',
        'generation': 8,
        'email': owner,
        'token': token,
      };
      final channel = tester.binding.defaultBinaryMessenger;
      channel.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async {
          if (call.method == 'read') return token;
          if (call.method == 'revokeSession') {
            expect(call.arguments['generation'], 8);
            snapshot = {'state': 'revoked', 'generation': 9};
          }
          return snapshot;
        },
      );
      final login = LoginPageProvider()..change(true);
      final user = UserdataProvider()..setUserdata(owner);
      final requests = <String>[];
      final check = Completer<http.Response>();
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider.value(value: login),
                ChangeNotifierProvider.value(value: user),
              ],
              child: const ActiveSessionGuard(child: SizedBox()),
            ),
          );
          await tester.pump();
          await expectLater(
            CommentDelete(comment_id: 7).deleteComment(),
            throwsException,
          );
          await tester.pump();
          expect(requests, ['DELETE', 'PATCH']);
          expect(login.isLogin, isTrue);
          check.complete(http.Response('', 401));
          await tester.pump();
          expect(login.isLogin, isFalse);
          expect(user.userdata, isNull);
          expect(snapshot['state'], 'revoked');
          await tester.pumpWidget(const SizedBox());
        },
        () => MockClient((req) async {
          expect(req.url.host, '127.0.0.1');
          expect(req.headers['authorization'], 'Bearer $token');
          requests.add(req.method);
          if (req.method == 'DELETE') return http.Response('', 401);
          expect(req.url.path, '/api/user/$owner');
          return check.future;
        }),
      );
    },
  );
}
