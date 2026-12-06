import 'package:google_sign_in/google_sign_in.dart';

typedef GoogleProfile = ({String email, String? name, String? photo});

class GoogleAccountPrompt {
  GoogleAccountPrompt({required this.initialize, required this.authenticate});

  final Future<void> Function() initialize;
  final Future<GoogleProfile> Function() authenticate;
  Future<void>? _initialization;

  static final platform = GoogleAccountPrompt(
    initialize: () => GoogleSignIn.instance.initialize(),
    authenticate: () async {
      final account = await GoogleSignIn.instance.authenticate();
      return (
        email: account.email,
        name: account.displayName,
        photo: account.photoUrl,
      );
    },
  );

  Future<void> ensureInitialized() async {
    final ready = _initialization ??= initialize();
    try {
      await ready;
    } catch (_) {
      if (identical(_initialization, ready)) _initialization = null;
      rethrow;
    }
  }

  Future<GoogleProfile?> select() async {
    await ensureInitialized();
    try {
      return await authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }
}
