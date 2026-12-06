import 'package:sdb_trainer/src/utils/account_session.dart';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/src/model/notification_draft.dart';
import 'package:sdb_trainer/src/model/notification.dart';
import 'package:http/http.dart' as http;
import 'package:sdb_trainer/localhost.dart';

class NotificationRepository {
  static Future<String> _loadNotificationdataAllFromServer(String? baseUrl) async {
    var url = Uri.parse("${baseUrl ?? LocalHost.getLocalHost()}/api/notification");
    var response = await http.get(url);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  static Future<NotificationList> loadNotificationdataAll({String? baseUrl}) async {
    String jsonString = await _loadNotificationdataAllFromServer(baseUrl);
    final jsonResponse = json.decode(jsonString);
    NotificationList notificationdatalist =
        NotificationList.fromJson(jsonResponse);
    return (notificationdatalist);
  }
}

class NotificationPost {
  final String title;
  final Content content;
  final List<dynamic>? images;
  final bool ispopup;
  final String baseUrl;
  final Future<void>? abort;
  NotificationPost({
    this.abort,
    String? baseUrl,
    required this.title,
    required this.content,
    required this.images,
    required this.ispopup,
  }) : baseUrl = baseUrl ?? LocalHost.getLocalHost();
  Future<String> _notificationPostFromServer() async {
    var formData = Map<String, dynamic>();
    formData["title"] = title;
    formData["content"] = content;
    formData["images"] = images;
    formData["ispopup"] = ispopup;

    var url = Uri.parse("$baseUrl/api/notificationcreate");
    final http.Response response;
    final client = http.Client();
    try {
      final request = http.AbortableRequest('POST', url, abortTrigger: abort)
        ..followRedirects = false
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(formData);
      response = await client.send(request).then(http.Response.fromStream).timeout(const Duration(seconds: 30));
    } on Exception {
      throw const UnconfirmedNoticeWrite();
    } finally {
      client.close();
    }
    if (response.statusCode == 200) {
      try {
        return utf8.decode(response.bodyBytes);
      } on FormatException {
        throw const UnconfirmedNoticeWrite();
      }
    }
    if ({400, 401, 403, 404, 413, 415, 422}.contains(response.statusCode)) {
      throw StateError('Notice rejected');
    }
    throw const UnconfirmedNoticeWrite();
  }

  Future<Map<String, dynamic>> postNotification() async {
    String jsonString = await _notificationPostFromServer();
    try {
      final value = jsonDecode(jsonString);
      if (value is Map<String, dynamic>) return value;
    } on FormatException {
      throw const UnconfirmedNoticeWrite();
    }
    throw const UnconfirmedNoticeWrite();
  }
}

class NotificationEdit {
  final Notification notification;
  NotificationEdit({
    required this.notification,
  });
  Future<String> _notificationEditFromServer() async {
    var formData = Map<String, dynamic>();
    formData["notification"] = jsonEncode(notification);

    var url = Uri.parse(LocalHost.getLocalHost() + "/api/notification");
    var response = await http.put(url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(formData));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<Map<String, dynamic>> editNotification() async {
    String jsonString = await _notificationEditFromServer();
    final jsonResponse = json.decode(jsonString);

    return (jsonResponse);
  }
}

class NotificationDelete {
  final int id;
  NotificationDelete({
    required this.id,
  });
  Future<String> _notificationDeleteFromServer() async {
    var url =
        Uri.parse(LocalHost.getLocalHost() + "/api/workout/" + id.toString());
    var response = await http.delete(url);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to delete');
    }
  }

  Future deleteWorkout() async {
    String jsonString = await _notificationDeleteFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class NotificationImageEdit {
  final int notification_id;
  final List<NotificationImage> file;
  final String baseUrl;
  final Future<String?> Function() readToken;
  final CancelToken? cancelToken;
  final ProgressCallback? onProgress;
  NotificationImageEdit({required this.notification_id, required this.file, this.cancelToken, this.onProgress,
      String? baseUrl, Future<String?> Function()? readToken})
      : baseUrl = baseUrl ?? LocalHost.getLocalHost(),
        readToken = readToken ?? _storedToken;

  static Future<String?> _storedToken() => appStorage.read(key: 'sdb_token');
  Future<Map<String, dynamic>> _patchHistoryImageFromServer() async {
    final formData = FormData();
    for (final image in file) {
      formData.files.add(MapEntry('files', MultipartFile.fromBytes(image.bytes,
          filename: image.name, contentType: DioMediaType.parse(image.mimeType))));
    }
    final token = await readToken();
    if (token == null || token.isEmpty) throw StateError('Login required');
    final dio = Dio(BaseOptions(followRedirects: false));
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '$baseUrl/api/temp/notificationimages/$notification_id',
        data: formData,
        cancelToken: cancelToken,
        onSendProgress: onProgress,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data?['id'] != notification_id) throw const UnconfirmedNoticeWrite();
      return response.data!;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      AccountSessions.platform.observeResponse(status, token);
      if ({400, 401, 403, 404, 413, 415, 422}.contains(status)) rethrow;
      throw const UnconfirmedNoticeWrite();
    } finally {
      dio.close();
    }
  }

  Future<Notification> patchHistoryImage() async {
    final reply = await _patchHistoryImageFromServer();
    try {
      final notice = Notification.fromJson(reply);
      final images = notice.images;
      if (images == null || images.length != file.length ||
          images.any((image) => image is! String || image.isEmpty) ||
          images.toSet().length != images.length) {
        throw const UnconfirmedNoticeWrite();
      }
      return notice;
    } catch (_) {
      throw const UnconfirmedNoticeWrite();
    }
  }
}
