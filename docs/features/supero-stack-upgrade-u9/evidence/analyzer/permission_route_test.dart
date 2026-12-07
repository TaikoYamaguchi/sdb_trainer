import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sdb_trainer/src/utils/util.dart';

void main() {
  for (final disposeFirst in [false, true]) {
    testWidgets(
      'denied notification permission with disposeFirst=$disposeFirst',
      (tester) async {
        const channel = MethodChannel(
          'flutter.baseflow.com/permissions/methods',
        );
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final reply = Completer<Map<int, int>>();
        var calls = 0;
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'requestPermissions');
          expect(call.arguments, [Permission.notification.value]);
          calls++;
          return reply.future;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        late BuildContext original;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                original = context;
                return const SizedBox();
              },
            ),
          ),
        );
        final decision = requestCameraPermission(original);
        await tester.pump();
        if (disposeFirst) await tester.pumpWidget(const SizedBox());
        reply.complete({
          Permission.notification.value: PermissionStatus.denied.index,
        });
        await tester.pumpAndSettle();
        expect(await decision, isFalse);
        expect(calls, 1);
        expect(
          find.byType(AlertDialog),
          disposeFirst ? findsNothing : findsOneWidget,
        );
      },
    );
  }
}
