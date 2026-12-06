import 'dart:io';
import 'package:dio/dio.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

class WriteRejected implements Exception {
  const WriteRejected();
  static bool confirmed(int? status) =>
      const {400, 401, 403, 404, 413, 415, 422}.contains(status);
}

Future<MultipartFile> accountImageFile(String path) async {
  try {
    return await MultipartFile.fromFile(path);
  } on FileSystemException {
    throw const WriteRejected();
  }
}

Future<Map<String, dynamic>> sendAccountImages({
  required String url,
  required FormData data,
  required SessionSnapshot owner,
  required CancelToken cancellation,
  ProgressCallback? onProgress,
}) async {
  if (cancellation.isCancelled || !await AccountSessions.platform.stillActive(owner) || cancellation.isCancelled) {
    throw const WriteRejected();
  }
  final dio = Dio(BaseOptions(followRedirects: false,
      connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 30)));
  try {
    final response = await dio.post<Map<String, dynamic>>(url, data: data,
      options: Options(headers: {'Authorization': 'Bearer ${owner.token}'}),
      cancelToken: cancellation, onSendProgress: onProgress);
    final result = response.data;
    if (result == null) throw const FormatException('Missing upload acknowledgement');
    return result;
  } on DioException catch (error) {
    final status = error.response?.statusCode;
    AccountSessions.platform.observeResponse(status, owner.token);
    if (WriteRejected.confirmed(status)) throw const WriteRejected();
    rethrow;
  } finally {
    dio.close();
  }
}
