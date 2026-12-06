import 'dart:async';
import 'dart:convert';
import 'package:sdb_trainer/src/utils/push_registration.dart';
import 'package:sdb_trainer/src/utils/provider_sessions.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<String> registeredInstallationId(
  Stream<String> ids,
  Future<void> Function() register, {
  Duration timeout = const Duration(seconds: 30),
  Future<void>? canceled,
}) async {
  final events = StreamIterator(ids);
  try {
    final registration = Future.wait([
      events.moveNext(),
      register().then((_) => true),
    ], eagerError: true);
    final results = await Future.any([
      registration,
      if (canceled != null) canceled.then<List<bool>>((_) => throw StateError('Registration superseded')),
    ]).timeout(timeout);
    if (!results.first || events.current.isEmpty) {
      throw StateError('Missing installation registration');
    }
    return events.current;
  } finally {
    await events.cancel();
  }
}

int _settingsRevision = 0;
Future<void> _pendingChange = Future.value();

// Keep acknowledged server and platform writes in the order requested by this app.
Future<void> _inOrder(Future<void> Function() change) {
  final result = _pendingChange.then((_) => change());
  _pendingChange = result.then<void>(
    (_) {},
    onError: (Object _, StackTrace _) {},
  );
  return result;
}

Completer<void>? _cancelRegistration;

void _invalidatePush() {
  ++_settingsRevision;
  _foreground = null;
  _cancelRegistration?.complete();
  _cancelRegistration = null;
}

Future<void> setUpPushLifecycle() async {
  AccountSessions.platform.beforeRevoke = (owner, deleted) async {
    unawaited(ProviderSessions.clear().catchError((Object _) {}));
    await clearPushForLogout(owner, deleted: deleted);
  };
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('FCM_ENABLED') == false) return;
  try {
    final stored = await PushRegistration.read();
    if (stored == null && await AccountSessions.platform.isNewInstallation &&
        await appStorage.read(key: 'sdb_fcm_token') == null) {
      await PushRegistration.released.save();
      return;
    }
    if (stored?.state == PushState.released) return;
    if (stored?.state == PushState.active && prefs.getBool('commentNotification') != false &&
        stored!.matches(await AccountSessions.platform.active())) {
      return;
    }
    _quarantineOnLaunch(stored?.id);
  } catch (_) {
    _quarantineOnLaunch(null);
  }
}

bool _quarantined = false;

void _quarantineOnLaunch(String? id) {
  // Suppress orphan delivery even when no account will sign in this launch.
  unawaited(_inOrder(() => _quarantine(id)).catchError((Object _) {}));
}

Future<void> _quarantine(String? expectedId) async {
  if (_quarantined) return;
  await _releaseNative(expectedId);
  _quarantined = true;
}

Future<void> _patchRegistration(SessionSnapshot owner, String id) async {
  final user = await UserFCMTokenEdit(fcmToken: id, bearer: owner.token!)
      .patchUserFCMToken().timeout(const Duration(seconds: 15));
  if (user?.email != owner.email) throw StateError('Unconfirmed push association');
}

Future<void> _releaseNative(String? expectedId) async {
  final messaging = FirebaseMessaging.instance;
  await messaging.setAutoInitEnabled(false);
  await messaging.setForegroundNotificationPresentationOptions();
  final id = await registeredInstallationId(messaging.onUnregistered, messaging.unregister);
  if (expectedId != null && id != expectedId) throw StateError('Unexpected installation released');
}

Future<void> _disable(PushRegistration receipt, SessionSnapshot owner,
    {required bool revokedAccount, bool deleted = false}) async {
  final uncertain = receipt.state == PushState.binding || receipt.state == PushState.uncertain;
  if (receipt.state == PushState.released) return;
  if (receipt.email != owner.email) throw StateError('Prior push cleanup pending');
  final pending = receipt.asState(uncertain ? PushState.uncertain : PushState.clearing);
  await pending.save();
  Future<void> release() async {
    await _releaseNative(pending.id);
    if (!deleted) {
      await _patchRegistration(owner, '');
      if (uncertain) throw StateError('Prior server write needs confirmation');
    }
    await appStorage.delete(key: 'sdb_fcm_token');
    await PushRegistration.released.save();
  }
  if (revokedAccount) {
    // The pending receipt prevents a later account from registering. Network
    // cleanup does not hold the secure-session transaction or delay local logout.
    unawaited(_inOrder(release).catchError((Object _) {}));
  } else {
    await release();
  }
}

Future<void> clearPushForLogout(SessionSnapshot owner, {bool deleted = false}) async {
  _invalidatePush();
  await _inOrder(() async {
    final receipt = await PushRegistration.read();
    if (receipt != null && receipt.email == owner.email) {
      await _disable(receipt, owner, revokedAccount: true, deleted: deleted);
    }
  });
}

Future<void> fcmSetting() async {
  _invalidatePush();
  final revision = _settingsRevision;
  final sessions = AccountSessions.platform;
  final epoch = sessions.epoch;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('FCM_ENABLED') == false || !sessions.current(epoch)) return;
  final account = await sessions.active();
  bool current() => revision == _settingsRevision && sessions.current(epoch);
  if (!current()) return;
  const channel = AndroidNotificationChannel('high_importance_channel', 'High Importance Notifications',
      description: 'This channel is used for important notifications.', importance: Importance.max);
  await _inOrder(() async {
    if (!current() || !await sessions.stillActive(account) || !current()) return;
    PushRegistration? stored;
    try {
      stored = await PushRegistration.read();
    } catch (_) {
      await _quarantine(null);
      rethrow;
    }
    if (stored == null || stored.state == PushState.binding || stored.state == PushState.uncertain ||
        (stored.state != PushState.released && stored.email != account.email)) {
      await _quarantine(stored?.id);
      throw StateError('Previous push registration needs recovery');
    }
    final messaging = FirebaseMessaging.instance;
    var enabled = prefs.getBool('commentNotification') ?? true;
    if (enabled) {
      final permission = await messaging.requestPermission(alert: true, announcement: true, badge: true,
          carPlay: true, criticalAlert: true, provisional: true, sound: true);
      if (!current()) return;
      enabled = permission.authorizationStatus == AuthorizationStatus.authorized ||
          permission.authorizationStatus == AuthorizationStatus.provisional;
    }
    if (!enabled) {
      await _disable(stored, account, revokedAccount: false);
      return;
    }
    if (stored.email == account.email && (stored.state == PushState.clearing ||
        stored.state == PushState.registering || (stored.state == PushState.active && !stored.matches(account)))) {
      await _disable(stored, account, revokedAccount: false);
      stored = PushRegistration.released;
    }
    if (stored.state != PushState.released && !(stored.state == PushState.active && stored.matches(account))) {
      throw StateError('Previous push registration needs recovery');
    }
    final candidate = PushRegistration(PushState.registering, email: account.email, generation: account.generation,
        id: stored.id, since: stored.since);
    await candidate.save();
    if (!current()) return;
    final canceled = Completer<void>();
    _cancelRegistration = canceled;
    late final String id;
    try {
      id = await registeredInstallationId(messaging.onRegistered, () async {
        _quarantined = false;
        await messaging.setAutoInitEnabled(true);
        if (current()) await messaging.register();
      }, canceled: canceled.future);
    } catch (_) {
      if (!current()) return;
      rethrow;
    } finally {
      if (identical(canceled, _cancelRegistration)) _cancelRegistration = null;
    }
    if (!current() || !await sessions.stillActive(account) || !current()) return;
    final binding = candidate.asState(PushState.binding, installation: id);
    await binding.save();
    await _patchRegistration(account, id);
    if (!current() || !await sessions.stillActive(account) || !current()) return;
    final accepted = binding.asState(PushState.active,
      start: stored.id == id && stored.since != null ? stored.since : DateTime.now().millisecondsSinceEpoch);
    await accepted.save();
    await appStorage.write(key: 'sdb_fcm_token', value: id);
    if (!current() || !await sessions.stillActive(account) || !current()) return;
    await messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    await FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    if (current()) _foreground = (channel: channel, owner: account, epoch: epoch, revision: revision, receipt: accepted);
  });
}

({
  AndroidNotificationChannel channel,
  PushRegistration receipt,
  SessionSnapshot owner,
  int epoch,
  int revision,
})?
_foreground;

Future<void> presentForegroundMessage(RemoteMessage message) async {
  final registration = _foreground;
  final notification = message.notification;
  final android = notification?.android;
  if (registration == null || notification == null || android == null ||
      !registration.receipt.covers(message.sentTime)) {
    return;
  }
  final sessions = AccountSessions.platform;
  final prefs = await SharedPreferences.getInstance();
  bool enabled() =>
      registration == _foreground &&
      sessions.current(registration.epoch) &&
      prefs.getBool('FCM_ENABLED') != false &&
      prefs.getBool('commentNotification') != false;
  if (!enabled() ||
      !await sessions.stillActive(registration.owner) ||
      !enabled()) {
    return;
  }
  final channel = registration.channel;
  await FlutterLocalNotificationsPlugin().show(
    id: (notification.hashCode & 0x3fffffff) + 1,
    payload: message.messageId == null ? null : jsonEncode({
      'type': 'feed', 'id': message.messageId, 'generation': registration.owner.generation,
    }),
    title: notification.title,
    body: notification.body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        icon: android.smallIcon,
      ),
    ),
  );
}
