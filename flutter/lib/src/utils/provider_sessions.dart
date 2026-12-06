import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/src/utils/google_account_prompt.dart';

enum LoginProvider { google, kakao, apple }

/// Serialize native handoffs across route disposal and a subsequent login page.
class ProviderSessions {
  static const _key = '_supero_login_provider';
  static Future<void> _tail = Future.value();

  static Future<void> _ordered(Future<void> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  static Future<void> _clear() async {
    final kind = await appStorage.read(key: _key);
    if (kind == null) return;
    switch (LoginProvider.values.byName(kind)) {
      case LoginProvider.google:
        await GoogleAccountPrompt.platform.ensureInitialized();
        await GoogleSignIn.instance.signOut();
      case LoginProvider.kakao:
        await TokenManagerProvider.instance.manager.clear();
      case LoginProvider.apple:
        await FirebaseAuth.instance.signOut();
    }
    await appStorage.delete(key: _key);
  }

  static Future<void> clear() => _ordered(_clear);

  static Future<void> run(LoginProvider provider, {
    required bool Function() valid, required bool Function() accepted,
    required Future<void> Function() handoff,
  }) => _ordered(() async {
    if (!valid()) return;
    await _clear();
    if (!valid()) return;
    await appStorage.write(key: _key, value: provider.name);
    try {
      if (valid()) await handoff();
    } finally {
      if (!accepted()) await _clear();
    }
  });
}
