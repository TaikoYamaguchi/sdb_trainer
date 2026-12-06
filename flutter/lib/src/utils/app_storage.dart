import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const appStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(
    resetOnError: false,
    migrateOnAlgorithmChange: false,
  ),
);
