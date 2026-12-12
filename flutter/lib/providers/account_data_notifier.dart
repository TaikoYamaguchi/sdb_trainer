import 'package:flutter/foundation.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

/// A detached account scope can still receive a response to an older request.
class AccountDataNotifier extends ChangeNotifier {
  bool _disposed = false;

  @protected
  bool get isAttached => !_disposed;

  @protected
  int get sessionEpoch => AccountSessions.platform.epoch;

  @protected
  bool accepts(int epoch) =>
      !_disposed && AccountSessions.platform.current(epoch);

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}


extension WorkoutAccountLifetime on AccountDataNotifier {
  bool ownsSession(int epoch) => !_disposed && AccountSessions.platform.current(epoch);
}
