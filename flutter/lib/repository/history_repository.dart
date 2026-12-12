import 'package:flutter/foundation.dart' show listEquals;
import 'package:sdb_trainer/src/utils/account_upload.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'dart:async' show Future;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:sdb_trainer/localhost.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/src/model/historydata.dart';

class ExerciseService {
  static Future<String> _loadSDBdataFromServer() async {
    const storage = appStorage;
    String? userEmail = await storage.read(key: "sdb_email");
    var url =
        Uri.parse("${LocalHost.getLocalHost()}/api/history/${userEmail!}");
    var response = await http.get(url).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  static Future<SDBdataList> loadSDBdata() async {
    String jsonString = await _loadSDBdataFromServer();
    final jsonResponse = json.decode(jsonString);
    SDBdataList sdbdata = SDBdataList.fromJson(jsonResponse);
    return (sdbdata);
  }
}

class HistorydataAll {
  static Future<String> _loadSDBdataFromServer() async {
    var url = Uri.parse("${LocalHost.getLocalHost()}/api/history");
    var response = await http.get(url).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  static Future<SDBdataList> loadSDBdataAll() async {
    String jsonString = await _loadSDBdataFromServer();
    final jsonResponse = json.decode(jsonString);
    SDBdataList sdbdata = SDBdataList.fromJson(jsonResponse);
    return (sdbdata);
  }
}

class HistorydataAllGetforChange {
  static Future<String> _loadSDBdataFromServer() async {
    var url = Uri.parse("${LocalHost.getLocalHost()}/api/historyallget");
    var response = await http.get(url);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  static Future<SDBdataList> loadSDBdataAllchange() async {
    String jsonString = await _loadSDBdataFromServer();
    final jsonResponse = json.decode(jsonString);
    SDBdataList sdbdata = SDBdataList.fromJson(jsonResponse);
    return (sdbdata);
  }
}

class HistorydataPagination {
  final int final_history_id;
  HistorydataPagination({
    required this.final_history_id,
  });

  Future<String> _loadSDBdataPageFromServer() async {
    var url = Uri.parse(
        "${LocalHost.getLocalHost()}/api/histories/$final_history_id");
    var response = await http.get(url);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<SDBdataList> loadSDBdataPagination() async {
    String jsonString = await _loadSDBdataPageFromServer();
    final jsonResponse = json.decode(jsonString);
    SDBdataList sdbdata = SDBdataList.fromJson(jsonResponse);
    return (sdbdata);
  }
}

class HistorydataFriends {
  Future<String> _loadFriendsSDBdataFromServer() async {
    const storage = appStorage;
    String? userEmail = await storage.read(key: "sdb_email");
    var url = Uri.parse(
        "${LocalHost.getLocalHost()}/api/historyFriends/$userEmail");
    var response = await http.get(url);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<SDBdataList> loadSDBdataFriends() async {
    String jsonString = await _loadFriendsSDBdataFromServer();
    final jsonResponse = json.decode(jsonString);
    SDBdataList sdbdata = SDBdataList.fromJson(jsonResponse);
    return (sdbdata);
  }
}

class HistorydataUserEmail {
  final String user_email;
  HistorydataUserEmail({
    required this.user_email,
  });
  Future<String> _loadUserEmailSDBdataFromServer() async {
    var url =
        Uri.parse("${LocalHost.getLocalHost()}/api/history/$user_email");
    var response = await http.get(url).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<SDBdataList> loadSDBdataUserEmail() async {
    String jsonString = await _loadUserEmailSDBdataFromServer();
    final jsonResponse = json.decode(jsonString);
    SDBdataList sdbdata = SDBdataList.fromJson(jsonResponse);
    return (sdbdata);
  }
}

class HistoryPost {
  final String user_email;
  final String nickname;
  final List<Exercises> exercises;
  final int new_record;
  final int workout_time;
  HistoryPost({
    required this.user_email,
    required this.exercises,
    required this.new_record,
    required this.workout_time,
    required this.nickname,
  });
  Future<String> _historyPostFromServer() async {
    var formData = <String, dynamic>{};
    formData["user_email"] = user_email;
    formData["exercises"] = jsonEncode(exercises);
    formData["new_record"] = new_record;
    formData["workout_time"] = workout_time;
    formData["like"] = [];
    formData["dislike"] = [];
    formData["image"] = [];
    formData["comment"] = "";
    formData["nickname"] = nickname;

    var url = Uri.parse("${LocalHost.getLocalHost()}/api/historycreate");
    var response = await http.post(url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(formData)).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<Map<String, dynamic>> postHistory() async {
    String jsonString = await _historyPostFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class HistoryLike {
  final int history_id;
  final String user_email;
  final String status;
  final String disorlike;
  HistoryLike(
      {required this.history_id,
      required this.user_email,
      required this.status,
      required this.disorlike});
  Future<String> _historyLikeFromServer() async {
    var formData = <String, dynamic>{};
    formData["history_id"] = history_id;
    formData["email"] = user_email;
    formData["status"] = status;
    formData["disorlike"] = disorlike;

    var url = Uri.parse(
        "${LocalHost.getLocalHost()}/api/history/likes/$history_id");
    var response = await http.patch(url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(formData)).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      if (WriteRejected.confirmed(response.statusCode)) throw const WriteRejected();
      throw StateError('History write was not acknowledged');
    }
  }

  Future<Map<String, dynamic>> patchHistoryLike() async {
    String jsonString = await _historyLikeFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class HistoryCommentEdit {
  final int history_id;
  final String user_email;
  final String comment;
  HistoryCommentEdit(
      {required this.history_id,
      required this.user_email,
      required this.comment});
  Future<String> _historyCommentFromServer() async {
    var formData = <String, dynamic>{};
    formData["id"] = history_id;
    formData["email"] = user_email;
    formData["comment"] = comment;

    var url = Uri.parse("${LocalHost.getLocalHost()}/api/history/comment/edit");
    var response = await http.patch(url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(formData)).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      if (WriteRejected.confirmed(response.statusCode)) throw const WriteRejected();
      throw StateError('History write was not acknowledged');
    }
  }

  Future<Map<String, dynamic>> patchHistoryComment() async {
    String jsonString = await _historyCommentFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class HistoryExercisesEdit {
  final int history_id;
  final String user_email;
  final List<Exercises> exercises;
  HistoryExercisesEdit(
      {required this.history_id,
      required this.user_email,
      required this.exercises});
  Future<String> _historyExercisesEditfromServer() async {
    var formData = <String, dynamic>{};
    formData["id"] = history_id;
    formData["email"] = user_email;
    formData["exercises"] = exercises;

    var url =
        Uri.parse("${LocalHost.getLocalHost()}/api/history/exercises/edit");
    var response = await http.patch(url,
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

  Future<Map<String, dynamic>> patchHistoryExercises() async {
    String jsonString = await _historyExercisesEditfromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class HistoryVisibleEdit {
  final int history_id;
  final String status;
  HistoryVisibleEdit({
    required this.history_id,
    required this.status,
  });
  Future<String> _historyVisibleEditfromServer() async {
    const storage = appStorage;
    String? token = await storage.read(key: "sdb_token");
    var formData = <String, dynamic>{};
    formData["history_id"] = history_id;
    formData["status"] = status;

    var url = Uri.parse("${LocalHost.getLocalHost()}/api/historyVisible");
    var response = await http.patch(url,
        headers: {
          "Content-Type": "application/json",
          HttpHeaders.authorizationHeader: 'Bearer $token',
        },
        body: json.encode(formData));
    AccountSessions.platform.observeResponse(response.statusCode, token);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<Map<String, dynamic>> patchHistoryVisible() async {
    String jsonString = await _historyVisibleEditfromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class HistoryDelete {
  final int history_id;
  final String? bearer;
  HistoryDelete({
    required this.history_id,
    this.bearer,
  });
  Future<String> _historyDeletefromServer() async {
    const storage = appStorage;
    final token = bearer ?? await storage.read(key: "sdb_token");

    var url = Uri.parse(
        "${LocalHost.getLocalHost()}/api/historyDelete/$history_id");
    var response = await http.delete(
      url,
      headers: {
        HttpHeaders.authorizationHeader: 'Bearer $token',
      },
    );
    AccountSessions.platform.observeResponse(response.statusCode, token);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<Map<String, dynamic>> deleteHistory() async {
    String jsonString = await _historyDeletefromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class HistoryImageEdit {
  final int history_id;
  final List<XFile> file;
  final List<dynamic> retained;
  final SessionSnapshot owner;
  final CancelToken cancellation;
  final ProgressCallback? onProgress;
  HistoryImageEdit({required this.history_id, required this.file, required this.retained, required this.owner,
      required this.cancellation, this.onProgress});
  Future<Map<String, dynamic>> _patchHistoryImageFromServer() async {
    final data = FormData();
    for (final image in file) {
      data.files.add(MapEntry('files', await accountImageFile(image.path)));
    }
    final record = await sendAccountImages(url: '${LocalHost.getLocalHost()}/api/temp/historyimages/$history_id',
      data: data, owner: owner, cancellation: cancellation, onProgress: onProgress);
    final images = record['image'];
    if (record['id'] != history_id || record['user_email'] != owner.email || images is! List ||
        images.length != retained.length + file.length || !listEquals(images.take(retained.length).toList(), retained) ||
        images.skip(retained.length).any((image) => image is! String || image.isEmpty)) {
      throw const FormatException('Unconfirmed feed attachments');
    }
    return record;
  }

  Future<SDBdata?> patchHistoryImage() async {
    final record = await _patchHistoryImageFromServer();
    return SDBdata.fromJson(record);
  }
}

class HistoryImagePut {
  final int history_id;
  final List<dynamic> images;
  final String bearer;
  HistoryImagePut({
    required this.bearer,
    required this.history_id,
    required this.images,
  });
  Future<String> _historyImageListEditfromServer() async {
    final token = bearer;
    var formData = <String, dynamic>{};
    formData["image"] = images;
    var url = Uri.parse(
        "${LocalHost.getLocalHost()}/api/temp/historyimages/$history_id");
    var response = await http.put(
      url,
      body: json.encode(formData),
      headers: {
        "Content-Type": "application/json",
        HttpHeaders.authorizationHeader: 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 20));
    AccountSessions.platform.observeResponse(response.statusCode, token);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      if (WriteRejected.confirmed(response.statusCode)) throw const WriteRejected();
      throw StateError('History write was not acknowledged');
    }
  }

  Future<Map<String, dynamic>> editHistoryListImage() async {
    String jsonString = await _historyImageListEditfromServer();
    final jsonResponse = json.decode(jsonString);
    if (jsonResponse is! Map<String, dynamic> || jsonResponse['id'] != history_id ||
        jsonResponse['image'] is! List || !listEquals(jsonResponse['image'] as List, images)) {
      throw const FormatException('Unconfirmed existing attachments');
    }
    return jsonResponse;
  }
}

class HistoryImageDelete {
  final int history_id;
  HistoryImageDelete({
    required this.history_id,
  });
  Future<String> _historyImageDeletefromServer() async {
    const storage = appStorage;
    String? token = await storage.read(key: "sdb_token");

    var url = Uri.parse(
        "${LocalHost.getLocalHost()}/api/remove/historyimages/$history_id");
    var response = await http.put(
      url,
      headers: {
        HttpHeaders.authorizationHeader: 'Bearer $token',
      },
    );
    AccountSessions.platform.observeResponse(response.statusCode, token);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<Map<String, dynamic>> deleteHistoryIamge() async {
    String jsonString = await _historyImageDeletefromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class HistoryEditAll {
  final List<SDBdata> sdbdatas;
  HistoryEditAll({
    required this.sdbdatas,
  });
  Future<String> _historyEditFromServer() async {
    var formData = <String, dynamic>{};
    formData["sdbdatas"] = jsonEncode(sdbdatas);
    var url = Uri.parse("${LocalHost.getLocalHost()}/api/history/all");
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

  Future<List<dynamic>> editHistory() async {
    String jsonString = await _historyEditFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}
