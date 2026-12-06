import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> fcmSetting() async {

  await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true);

  // foreground에서의 푸시 알림 표시를 위한 알림 중요도 설정
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
  );
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true, // Required to display a heads up notification
    badge: true,
    sound: true,
  );

  // foreground에서의 푸시 알림 표시를 위한 local notifications 설정
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  _foregroundChannel = channel;

  // 사용자가 푸시 알림을 허용했는지 확인 (optional)
  SharedPreferences prefs = await SharedPreferences.getInstance();

  final isNotificationEnabled = await prefs.getBool('commentNotification');
  if (isNotificationEnabled == false) {
    FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: false, badge: false, sound: false);
    UserFCMTokenEdit(fcmToken: "").patchUserFCMToken();
  } else {
    final isFCMEnabled = await prefs.getBool('FCM_ENABLED');
    if (isFCMEnabled == null || isFCMEnabled) {
      // firebase token 발급
      String? firebaseToken = await FirebaseMessaging.instance.getToken();
      const storage = FlutterSecureStorage();

      if (firebaseToken != null) {
        try {
          String? stored_fcm_token = await storage.read(key: "sdb_fcm_token");
          if (stored_fcm_token == firebaseToken) {
            null;
            UserFCMTokenEdit(fcmToken: firebaseToken).patchUserFCMToken();
            await storage.write(key: "sdb_fcm_token", value: firebaseToken);
          } else {
            UserFCMTokenEdit(fcmToken: firebaseToken).patchUserFCMToken();
            await storage.write(key: "sdb_fcm_token", value: firebaseToken);
          }
        } catch (e) {
          UserFCMTokenEdit(fcmToken: firebaseToken).patchUserFCMToken();
          await storage.write(key: "sdb_fcm_token", value: firebaseToken);
        }

        // 서버로 firebase token 갱신
      }
    }
  }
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
      android: AndroidNotificationDetails(channel.id, channel.name,
          channelDescription: channel.description, icon: android.smallIcon),
    ),
  );
}
