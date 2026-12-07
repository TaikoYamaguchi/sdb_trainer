import 'dart:async';
import 'package:dio/dio.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/repository/notification_repository.dart';
import 'package:sdb_trainer/src/model/notification_draft.dart';

class NotificationdataProvider extends AccountDataNotifier {
  NotificationdataProvider({this.baseUrl, this.readToken});
  final String? baseUrl;
  final Future<String?> Function()? readToken;
  dynamic _notificationdata;
  dynamic get notificationdata => _notificationdata;


  dynamic getdata() async {
    final epoch = sessionEpoch;
    await NotificationRepository.loadNotificationdataAll(baseUrl: baseUrl).then((value) {
      if (!accepts(epoch)) return;
      _notificationdata = value;
      notifyListeners();
    });
  }

  NotificationSubmission beginSubmission({ProgressCallback? onProgress}) {
    final epoch = sessionEpoch;
    final cancelToken = CancelToken();
    final abort = Completer<void>();
    String? bearer;
    void requireOwner() {
      if (!accepts(epoch) || cancelToken.isCancelled) throw StateError('Submission closed');
    }
    return NotificationSubmission(
      cancelUpload: () {
        if (!abort.isCompleted) abort.complete();
        cancelToken.cancel();
      },
      create: (noti) async {
        requireOwner();
        bearer = readToken == null ? (await AccountSessions.platform.active()).token : await readToken!();
        requireOwner();
        if (bearer == null || bearer!.isEmpty) throw StateError('Login required');
        final result = await NotificationPost(baseUrl: baseUrl, abort: abort.future, title: noti.title, content: noti.content,
            images: noti.images, ispopup: noti.ispopup).postNotification();
        final id = result['id'];
        if (id is! int || id <= 0) throw const UnconfirmedNoticeWrite();
        return id;
      },
      upload: (id, files) async {
        requireOwner();
        await NotificationImageEdit(baseUrl: baseUrl, readToken: () async {
          requireOwner();
          return bearer;
        }, notification_id: id, file: files, cancelToken: cancelToken,
          onProgress: onProgress).patchHistoryImage();
      },
    );
  }

  dynamic editdata(dynamic noti) async {
    NotificationEdit(notification: noti).editNotification().then((value){
      getdata();
    });
  }

}