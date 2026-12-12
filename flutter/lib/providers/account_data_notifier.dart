import 'dart:async';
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
  bool ownsSession(int epoch) => accepts(epoch);
}

// A finish refresh uses the provider's existing virtual read. The ordinary
// reader consults this context immediately before publishing its response.
class WorkoutRefresh {
  WorkoutRefresh(this.provider, this.confirmOwner, {this.email, this.eligible});

  final AccountDataNotifier provider;
  final Future<bool> Function() confirmOwner;
  final String? email;
  final bool Function()? eligible;
  static final _key = Object();

  static WorkoutRefresh? current(AccountDataNotifier provider) {
    final scope = Zone.current[_key] as WorkoutRefresh?;
    return identical(scope?.provider, provider) ? scope : null;
  }

  Future<void> read(FutureOr<dynamic> Function() fetch) async {
    await runZoned(fetch, zoneValues: {_key: this});
  }
}
