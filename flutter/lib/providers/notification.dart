import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/repository/notification_repository.dart';
import 'package:sdb_trainer/src/model/notification_draft.dart';

class NotificationdataProvider extends AccountDataNotifier {
  NotificationdataProvider({this.baseUrl, this.readToken});
  final String? baseUrl;
  final Future<String?> Function()? readToken;
  var _notificationdata;
  get notificationdata => _notificationdata;


  getdata() async {
    final epoch = sessionEpoch;
    await NotificationRepository.loadNotificationdataAll().then((value) {
      if (!accepts(epoch)) return;
      _notificationdata = value;
      notifyListeners();
    });
  }

  NotificationSubmission beginSubmission() => NotificationSubmission(
    create: (noti) async {
      final result = await NotificationPost(baseUrl: baseUrl, title: noti.title, content: noti.content,
          images: noti.images, ispopup: noti.ispopup).postNotification();
      final id = result['id'];
      if (id is! int || id <= 0) throw const FormatException('Notification ID is missing');
      return id;
    },
    upload: (id, files) async {
      await NotificationImageEdit(baseUrl: baseUrl, readToken: readToken, notification_id: id, file: files).patchHistoryImage();
    },
  );

  editdata(noti) async {
    NotificationEdit(notification: noti).editNotification().then((value){
      getdata();
    });
  }

}