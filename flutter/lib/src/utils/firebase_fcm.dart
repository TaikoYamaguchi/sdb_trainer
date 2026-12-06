import 'dart:async';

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
}) async {
  final events = StreamIterator(ids);
  try {
    final results = await Future.wait([
      events.moveNext(),
      register().then((_) => true),
    ], eagerError: true).timeout(timeout);
    if (!results.first || events.current.isEmpty) {
      throw StateError('Missing installation registration');
    }
    return events.current;
  } finally {
    await events.cancel();
  }
}

Future<void> fcmSetting() async {
  final sessions = AccountSessions.platform;
  final epoch = sessions.epoch;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('FCM_ENABLED') == false || !sessions.current(epoch)) return;
  final enabled = prefs.getBool('commentNotification') ?? true;
  final account = await sessions.active();
  if (!sessions.current(epoch)) return;
  Future<bool> sameAccount() async =>
      sessions.current(epoch) &&
      await sessions.active() == account &&
      sessions.current(epoch);

  Future<void> updateRegistration(String id) async {
    if (!await sameAccount()) return;
    final user = await UserFCMTokenEdit(
      fcmToken: id,
      bearer: account.token!,
    ).patchUserFCMToken();
    if (user?.email != account.email) {
      throw StateError('Push settings were not acknowledged');
    }
    if (!await sameAccount()) return;
    if (id.isEmpty) {
      await appStorage.delete(key: 'sdb_fcm_token');
    } else {
      await appStorage.write(key: 'sdb_fcm_token', value: id);
    }
  }

  if (enabled) {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );
  }

  // foreground에서의 푸시 알림 표시를 위한 알림 중요도 설정
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
  );
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: enabled,
    badge: enabled,
    sound: enabled,
  );

  // foreground에서의 푸시 알림 표시를 위한 local notifications 설정
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  _foregroundChannel = channel;

  if (!enabled) {
    await updateRegistration('');
    return;
  }
  if (!await sameAccount()) return;
  final messaging = FirebaseMessaging.instance;
  final id = await registeredInstallationId(
    messaging.onRegistered,
    messaging.register,
  );
  await updateRegistration(id);
}

AndroidNotificationChannel? _foregroundChannel;

Future<void> presentForegroundMessage(RemoteMessage message) async {
  final channel = _foregroundChannel;
  final notification = message.notification;
  final android = notification?.android;
  if (channel == null || notification == null || android == null) return;
  await FlutterLocalNotificationsPlugin().show(
    id: notification.hashCode,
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
