import 'package:sdb_trainer/src/utils/account_upload.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
// ignore_for_file: unnecessary_null_comparison

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sdb_trainer/localhost.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';
import 'package:dio/dio.dart';

class FamousRepository {
  static Future<String> _loadFamousdataFromServer() async {
    var url = Uri.parse(LocalHost.getLocalHost() + "/api/famous");
    var response = await http.get(url).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  static Future<FamousList> loadFamousdata() async {
    String jsonString = await _loadFamousdataFromServer();
    final jsonResponse = json.decode(jsonString);
    FamousList famousdata = FamousList.fromJson(jsonResponse);
    return (famousdata);
  }
}

class FamousLike {
  final int famous_id;
  final String user_email;
  final String status;
  final String disorlike;
  FamousLike(
      {required this.famous_id,
      required this.user_email,
      required this.status,
      required this.disorlike});
  Future<String> _famousLikeFromServer() async {
    var formData = new Map<String, dynamic>();
    formData["famous_id"] = famous_id;
    formData["email"] = user_email;
    formData["status"] = status;
    formData["disorlike"] = disorlike;

    var url =
        Uri.parse(LocalHost.getLocalHost() + "/api/famous/likes/${famous_id}");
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

  Future<Map<String, dynamic>> patchFamousLike() async {
    String jsonString = await _famousLikeFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class ProgramSubscribe {
  final int id;
  ProgramSubscribe({
    required this.id,
  });
  Future<String> _programSubscribeFromServer() async {
    var formData = new Map<String, dynamic>();
    formData["id"] = id;

    var url =
        Uri.parse(LocalHost.getLocalHost() + "/api/famoussubscribe/${id}");
    var response = await http.get(url);
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.

      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      throw Exception('Failed to load post');
    }
  }

  Future<Map<String, dynamic>> subscribeProgram() async {
    String jsonString = await _programSubscribeFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class ProgramPost {
  final String user_email;
  final int type;
  final String image;
  final Routinedatas routinedata;
  final int level;
  final List<dynamic> category;
  ProgramPost({
    required this.user_email,
    required this.type,
    required this.image,
    required this.routinedata,
    required this.level,
    required this.category,
  });
  Future<String> _programPostFromServer() async {
    var formData = new Map<String, dynamic>();
    formData["user_email"] = user_email;
    formData["type"] = type;
    formData["id"] = 0;
    formData["image"] = image;
    formData["routinedata"] = routinedata;
    formData["like"] = [];
    formData["dislike"] = [];
    formData["level"] = level;
    formData["subscribe"] = 0;
    formData["category"] = category;

    var url = Uri.parse(LocalHost.getLocalHost() + "/api/famouscreate");
    var response = await http.post(url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(formData)).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      // 만약 서버가 OK 응답을 반환하면, JSON을 파싱합니다.
      return utf8.decode(response.bodyBytes);
    } else {
      // 만약 응답이 OK가 아니면, 에러를 던집니다.
      if (WriteRejected.confirmed(response.statusCode)) throw const WriteRejected();
      throw StateError('Program creation was not acknowledged');
    }
  }

  Future<Map<String, dynamic>> postProgram() async {
    String jsonString = await _programPostFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class FamousEdit {
  final String user_email;
  final int id;
  final List<Routinedatas> famousdatas;
  FamousEdit({
    required this.user_email,
    required this.id,
    required this.famousdatas,
  });
  Future<String> _workoutEditFromServer() async {
    var formData = new Map<String, dynamic>();
    formData["user_email"] = user_email;
    formData["id"] = id;
    formData["famousdatas"] = jsonEncode(famousdatas);

    var url = Uri.parse(LocalHost.getLocalHost() + "/api/workout");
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

  Future<Map<String, dynamic>> editWorkout() async {
    String jsonString = await _workoutEditFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class WorkoutDelete {
  final int id;
  WorkoutDelete({
    required this.id,
  });
  Future<String> _workoutDeleteFromServer() async {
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
    String jsonString = await _workoutDeleteFromServer();
    final jsonResponse = json.decode(jsonString);
    return (jsonResponse);
  }
}

class FamousImageEdit {
  final int famous_id;
  final dynamic file;
  final SessionSnapshot owner;
  final CancelToken cancellation;
  final ProgressCallback? onProgress;
  FamousImageEdit({required this.famous_id, required this.file, required this.owner,
      required this.cancellation, this.onProgress});
  Future<Map<String, dynamic>> _patchFamousImageFromServer() async {
    final data = FormData.fromMap({'file': await accountImageFile(file)});
    final record = await sendAccountImages(url: '${LocalHost.getLocalHost()}/api/temp/famousimages/$famous_id',
        data: data, owner: owner, cancellation: cancellation, onProgress: onProgress);
    if (record['id'] != famous_id || record['user_email'] != owner.email ||
        record['image'] is! String || (record['image'] as String).isEmpty) {
      throw const FormatException('Unconfirmed program image');
    }
    return record;
  }

  Future<Famous?> patchFamousImage() async {
    final record = await _patchFamousImageFromServer();
    return Famous.fromJson(record);
  }
}
