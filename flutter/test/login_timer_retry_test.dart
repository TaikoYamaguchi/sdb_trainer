import 'fixtures/login_timer_recovery.dart';

void main() => checkLoginTimer(
  const String.fromEnvironment('U9_TIMER_CASE', defaultValue: 'retry'),
);
