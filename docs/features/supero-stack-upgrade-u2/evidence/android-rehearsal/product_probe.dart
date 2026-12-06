// Compiled solely in the synthetic full-application build. Observe the real element/provider tree.
import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/app.dart';
import 'package:sdb_trainer/pages/login/login.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/src/utils/notification.dart';
import 'package:sdb_trainer/src/utils/util.dart';

const storageChannel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

Element? locate(bool Function(Widget widget) test) {
  Element? found;
  void scan(Element element) {
    if (found != null) return;
    if (test(element.widget)) { found = element; return; }
    element.visitChildren(scan);
  }
  final root = WidgetsBinding.instance.rootElement;
  if (root != null) scan(root);
  return found;
}

Future<void> verifyTimerNotification({required bool present}) async {
  final elapsed = Stopwatch()..start();
  var consecutive = 0;
  var samples = 0;
  while (elapsed.elapsed < const Duration(seconds: 5)) {
    final remaining = const Duration(seconds: 5) - elapsed.elapsed;
    final active = await notifications.getActiveNotifications().timeout(remaining);
    if (elapsed.elapsed >= const Duration(seconds: 5)) break;
    final timer = active.where((notice) => notice.id == 0).toList();
    if (timer.any((notice) => notice.channelId != 'Supero' || notice.tag != null)) {
      throw StateError('Unexpected channel or tag for timer ID 0');
    }
    samples++;
    consecutive = (timer.isNotEmpty == present) ? consecutive + 1 : 0;
    if (consecutive >= (present ? 1 : 3)) {
      print('U2_TIMER_OBSERVED id=0 present=$present samples=$samples elapsed_ms=${elapsed.elapsedMilliseconds}');
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
  throw StateError('Timer ID 0 did not reach present=$present in five seconds ($samples samples)');
}

Future<void> observeUpdate() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
  Future<String> mode() async {
    final response = await (await client.getUrl(Uri.parse('http://127.0.0.1:19127/lab'))).close();
    final data = jsonDecode(await utf8.decodeStream(response));
    if (data['isolation'] != 'u2-api30-loopback') throw StateError('Unexpected fixture');
    return data['mode'] as String;
  }
  try {
    var stage = await mode();
    if (stage == 'new-product') return;
    var retryReported = false;
    for (var i=0; i<240; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final app = locate((w) => w is App);
      if (app == null) continue;
      final login = locate((w) => w is LoginPage);
      final protected = locate((w) => w is IndexedStack && w.children.length==5);
      if (stage == 'product-outage' && login != null && protected == null) {
        final retry = locate((w) => w is TextButton && w.child is Text &&
            (w.child as Text).data == '계정 복원 다시 시도');
        if (retry != null) {
          final snapshot = await storageChannel.invokeMapMethod('sessionSnapshot', {});
          if (snapshot?['state'] != 'legacy') throw StateError('Outage changed prior account');
          if (!retryReported) { print('U2_PRODUCT_OUTAGE_CLOSED'); retryReported = true; }
          stage = await mode();
          if (stage == 'product-after-retry') (retry.widget as TextButton).onPressed!();
        }
        continue;
      }
      if (stage == 'product-expired' || stage == 'product-revoked') {
        final snapshot = await storageChannel.invokeMapMethod('sessionSnapshot', {});
        if (snapshot?['state'] != 'revoked' || login == null || protected != null) continue;
        if (await appStorage.read(key:'sdb_email') != null || await appStorage.read(key:'sdb_token') != null) {
          throw StateError('Revoked compatibility pair visible');
        }
      } else {
        if (protected == null || login != null) continue;
        if (app.read<UserdataProvider>().userdata?.email != 'prior7@example.invalid') continue;
        final workout = app.read<WorkoutdataProvider>().workoutdata;
        if (workout == null) continue;
        final routine = workout.routinedatas.single;
        if (routine.name != 'Lab exercise order' || routine.exercises.single.sets[1].weight != 52) {
          throw StateError('Unexpected restored workout');
        }
        final snapshot = await storageChannel.invokeMapMethod('sessionSnapshot', {});
        if (snapshot?['generation'] != 1 || snapshot?['state'] != 'active') throw StateError('Unconfirmed restored session');
        if (stage == 'product-logout') {
          final timer = app.read<RoutineTimeProvider>();
          if (timer.isstarted) throw StateError('Unexpected synthetic workout timer at start');
          await timer.routinecheck(0);
          if (!timer.isstarted) throw StateError('Routine provider did not start');
          await verifyTimerNotification(present: true);
          await timer.routinecheck(0);
          if (timer.isstarted) throw StateError('Routine provider did not stop');
          await verifyTimerNotification(present: false);
          if (!app.mounted || !await userLogOut(app)) throw StateError('Product logout failed');
          stage = 'product-revoked';
          continue;
        }
      }
      if (await appStorage.read(key:'sdb_theme') != 'dark' || await appStorage.read(key:'sdb_fontSize') != '0.9' ||
          await appStorage.read(key:'sdb_HomeExList') != '["바벨 스쿼트","바벨 데드리프트","바벨 벤치 프레스"]') {
        throw StateError('Unrelated preferences changed');
      }
      print('U2_PRODUCT_UPDATE_PASS $stage');
      return;
    }
    throw StateError('Product route timed out at $stage');
  } catch (error) {
    print('U2_PRODUCT_UPDATE_FAILED ${error.runtimeType} $error');
  } finally {
    client.close();
  }
}
