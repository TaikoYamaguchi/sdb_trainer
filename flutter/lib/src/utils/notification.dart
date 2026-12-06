import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';

final notifications = FlutterLocalNotificationsPlugin();
final _localResponses = StreamController<String>.broadcast();
Stream<String> get localNotificationResponses => _localResponses.stream;

void _onLocalResponse(NotificationResponse response) {
  if (response.id == 0 || response.payload == null) return;
  _localResponses.add(response.payload!);
}

Future<String?> localLaunchPayload() async {
  final launch = await notifications.getNotificationAppLaunchDetails();
  final response = launch?.notificationResponse;
  return launch?.didNotificationLaunchApp == true && response?.id != 0 ? response?.payload : null;
}


Future<void> initLocalNotificationPlugin({
  Future<bool?> Function(InitializationSettings)? initialize,
}) async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('launch_background');
  DarwinInitializationSettings initializationSettingsiOS =
      const DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
  InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsiOS,
    macOS: initializationSettingsiOS,
  );
  final initialized = await (initialize == null
      ? notifications.initialize(settings: initializationSettings, onDidReceiveNotificationResponse: _onLocalResponse)
      : initialize(initializationSettings));
  if (initialized != true) {
    throw StateError('The native notification plugin did not initialize.');
  }
}

Future<void> showNotificationWithChronometer(DateTime _starttime) async {
  final AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
        'Supero',
        'Supero',
        channelDescription: 'Supero에서는 운동을 지원합니다',
        importance: Importance.max,
        priority: Priority.high,
        when: _starttime.millisecondsSinceEpoch,
        usesChronometer: true,
        ongoing: true,
        autoCancel: false,
        icon: 'ic_stat_supero',
        color: Colors.black,
      );
  var iosDetails = const DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );
  final NotificationDetails platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
    iOS: iosDetails,
  );
  await notifications.show(
    id: 0,
    title: '운동이 진행 중 이에요',
    body: "알림은 운동 종료시 사라져요!",
    notificationDetails: platformChannelSpecifics,
    payload: 'item x',
  );
}

Future<void> cancelNotificationWithChronometer() async {
  await notifications.cancel(id: 0);
}
