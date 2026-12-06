import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

/// Verifies the account already accepted by the login/restore screen.
class ActiveSessionGuard extends StatefulWidget {
  const ActiveSessionGuard({super.key, required this.child});
  final Widget child;

  @override
  State<ActiveSessionGuard> createState() => _ActiveSessionGuardState();
}

class _ActiveSessionGuardState extends State<ActiveSessionGuard>
    with WidgetsBindingObserver {
  final sessions = AccountSessions.platform;
  late final StreamSubscription<String> _refusals;
  Timer? _timer;
  int? _checking;
  bool _signedIn = false;
  bool _locked = false;
  bool _retry = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refusals = sessions.refusedBearers.listen(
      (bearer) => _verify(bearer: bearer),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final signedIn = context.watch<LoginPageProvider>().isLogin;
    if (signedIn == _signedIn) return;
    _signedIn = signedIn;
    _locked = _retry = false;
    _timer?.cancel();
    if (signedIn) _scheduleExpiry();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _signedIn) _verify();
  }

  DateTime? _expires(String token) {
    final segments = token.split('.');
    if (segments.length != 3) return null;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(segments[1]))),
      );
      final seconds = payload is Map ? payload['exp'] : null;
      if (seconds is num) {
        return DateTime.fromMillisecondsSinceEpoch(
          (seconds * 1000).round(),
          isUtc: true,
        );
      }
    } on FormatException {
      return null;
    } on RangeError {
      return null;
    }
    return null;
  }

  bool _current(int epoch) => mounted && _signedIn && sessions.current(epoch);

  Future<void> _scheduleExpiry() async {
    final epoch = sessions.epoch;
    try {
      final owner = await sessions.active();
      if (!_current(epoch)) return;
      final expiry = _expires(owner.token!);
      if (expiry == null) return;
      _armDeadline(epoch, expiry.difference(DateTime.now()));
    } catch (_) {
      if (_current(epoch)) {
        setState(() {
          _locked = true;
          _retry = true;
        });
      }
    }
  }

  void _armDeadline(int epoch, Duration wait) {
    _timer?.cancel();
    _timer = Timer(wait.isNegative ? Duration.zero : wait, () {
      if (!_current(epoch)) return;
      setState(() => _locked = true);
      _verify(deadline: true);
    });
  }

  Future<void> _verify({String? bearer, bool deadline = false}) async {
    final epoch = sessions.epoch;
    if (!_current(epoch)) return;
    try {
      final owner = await sessions.active();
      if (!_current(epoch) ||
          (bearer != null && bearer != owner.token)) {
        return;
      }
      final expiry = _expires(owner.token!);
      if (deadline || (expiry != null && !expiry.isAfter(DateTime.now()))) {
        setState(() => _locked = true);
      }
      if (_checking == epoch) return;
      _checking = epoch;
      try {
        final user = await UserService.verifySession(
          owner.email!,
          owner.token!,
        ).timeout(const Duration(seconds: 15));
        if (!_current(epoch) ||
            !await sessions.stillActive(owner) ||
            !_current(epoch) || !mounted) {
          return;
        }
        if (user == null) {
          final login = context.read<LoginPageProvider>();
          final profile = context.read<UserdataProvider>();
          final clearing = sessions.revoke(expected: owner.generation);
          profile.clearAccount();
          login.closeAccount();
          await clearing;
        } else {
          setState(() {
            _retry = false;
            _locked = false;
          });
          if (expiry != null) {
            final remaining = expiry.difference(DateTime.now());
            _armDeadline(epoch, remaining.isNegative ? const Duration(minutes: 1) : remaining);
          }
        }
      } finally {
        if (_checking == epoch) _checking = null;
      }
    } catch (_) {
      if (_current(epoch)) setState(() => _retry = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _refusals.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Offstage(offstage: _locked, child: ExcludeFocus(excluding: _locked, child: widget.child)),
          if (_signedIn && (_locked || _retry))
            Align(
              alignment: _locked ? Alignment.center : Alignment.bottomCenter,
              child: Material(
                child: _retry
                    ? TextButton(
                        onPressed: _verify,
                        child: const Text('로그인 상태 다시 확인'),
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
