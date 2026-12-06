import 'package:flutter_test/flutter_test.dart';

import 'login_success_test.dart' show verifyLoginHandoff;

void main() {
  testWidgets(
    'real Google button coalesces gestures and publishes the verified account before FCM',
    (tester) => verifyLoginHandoff(tester, useGoogle: true),
  );
}
