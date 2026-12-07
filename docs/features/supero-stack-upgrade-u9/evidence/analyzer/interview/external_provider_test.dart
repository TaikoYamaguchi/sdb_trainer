import 'package:flutter_test/flutter_test.dart';
import 'package:sdb_trainer/providers/interviewdata.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

import 'external_provider.dart';

void main() {
  test('concrete external provider reconciles a live epoch exactly once', () {
    final provider = IndependentProvider();
    final epoch = AccountSessions.platform.epoch;
    expect(reconcileInterviewSubmission(provider, epoch), isTrue);
    expect(provider.refreshes, 1);
    expect(reconcileInterviewSubmission(provider, epoch - 1), isFalse);
    provider.dispose();
    expect(reconcileInterviewSubmission(provider, epoch), isFalse);
    expect(provider.refreshes, 1);
  });
}
