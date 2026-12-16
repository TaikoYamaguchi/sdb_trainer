import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_ios/google_sign_in_ios.dart';
import 'package:google_sign_in_ios/src/messages.g.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:http_parser/http_parser.dart';
import 'package:uuid/uuid.dart';

class Host extends GoogleSignInApi {
  String? client;
  int exits = 0;
  bool cancel = true;
  @override
  Future<void> configure(PlatformConfigurationParams params) async {
    client = params.clientId;
    expect(params.serverClientId, 'server.invalid');
  }

  SignInSuccess result(String id, {String? code}) => SignInSuccess(
    user: UserData(email: '$id@example.invalid', userId: id, idToken: 'id-$id'),
    accessToken: 'access-$id',
    grantedScopes: ['email'],
    serverAuthCode: code,
  );
  @override
  Future<SignInResult> signIn(List<String> scopes, String? nonce) async {
    expect(scopes, ['email']);
    expect(nonce, 'test-nonce');
    return cancel
        ? SignInFailure(type: GoogleSignInErrorCode.canceled)
        : result('alice', code: 'one-time');
  }

  @override
  Future<SignInResult> getRefreshedAuthorizationTokens(String userId) async =>
      result(userId);
  @override
  Future<void> signOut() async {
    exits++;
  }
}

void main() {
  test(
    'iOS host config, cancellation, account isolation and sign-out clear',
    () async {
      final host = Host();
      final ios = GoogleSignInIOS(api: host);
      await ios.init(
        const InitParameters(
          clientId: 'client.invalid',
          serverClientId: 'server.invalid',
          nonce: 'test-nonce',
        ),
      );
      expect(host.client, 'client.invalid');
      const params = AuthenticateParameters(scopeHint: ['email']);
      await expectLater(
        ios.authenticate(params),
        throwsA(
          isA<GoogleSignInException>().having(
            (e) => e.code,
            'reason',
            GoogleSignInExceptionCode.canceled,
          ),
        ),
      );
      host.cancel = false;
      final auth = await ios.authenticate(params);
      expect(auth.user.id, 'alice');
      expect(auth.user.email, 'alice@example.invalid');
      expect(auth.authenticationTokens.idToken, 'id-alice');
      AuthorizationRequestDetails request(String user) =>
          AuthorizationRequestDetails(
            scopes: ['email'],
            userId: user,
            email: '$user@example.invalid',
            promptIfUnauthorized: false,
          );
      Future<String?> code(String id) async =>
          (await ios.serverAuthorizationTokensForScopes(
            ServerAuthorizationTokensForScopesParameters(request: request(id)),
          ))?.serverAuthCode;
      expect(await code('bob'), isNull);
      expect(await code('alice'), 'one-time');
      final access = await ios.clientAuthorizationTokensForScopes(
        ClientAuthorizationTokensForScopesParameters(request: request('bob')),
      );
      expect(access?.accessToken, 'access-bob');
      await ios.signOut(const SignOutParams());
      expect(host.exits, 1);
      expect(await code('alice'), isNull);
    },
  );
  test('quoted multipart boundary and escaped filename survive parsing', () {
    final type = MediaType.parse(
      r'multipart/form-data; boundary="x;y"; name="a\"b"',
    );
    expect(type.parameters, {'boundary': 'x;y', 'name': 'a"b'});
    expect(MediaType.parse(type.toString()).parameters, type.parameters);
    expect(
      () => MediaType.parse('text/plain; p="unterminated'),
      throwsFormatException,
    );
  });
  test(
    'single-byte fragmentation, malformed, truncated and oversized chunks',
    () async {
      final bytes = [0, 1, 2, 127, 128, 255];
      final split = Stream.fromIterable(
        chunkedCoding.encode(bytes).map((e) => [e]),
      );
      expect(
        await split.transform(chunkedCoding.decoder).expand((b) => b).toList(),
        bytes,
      );
      for (final raw in [
        'z\r\n',
        '2\r\nx',
        '1\r\nx\n0\r\n\r\n',
        '800000000001\r\n',
        'ffffffffffffffffffff\r\n',
      ]) {
        expect(
          () => chunkedCoding.decode(ascii.encode(raw)),
          throwsFormatException,
        );
      }
    },
  );
  test('RFC 850 UTC year +50 inclusive, +51 rolls to preceding century', () {
    final now = DateTime.now().toUtc().year;
    for (final n in [50, 51]) {
      final yy = ((now + n) % 100).toString().padLeft(2, '0');
      final candidate = now - now % 100 + int.parse(yy);
      expect(
        parseHttpDate('Sunday, 06-Nov-$yy 08:49:37 GMT'),
        DateTime.utc(
          candidate > now + 50 ? candidate - 100 : candidate,
          11,
          6,
          8,
          49,
          37,
        ),
      );
    }
  });
  test('UUID v4 variant and cache key uniqueness', () {
    final pattern = RegExp(
      r'^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$',
    );
    final ids = List.generate(1024, (_) => const Uuid().v4());
    expect(ids.toSet(), hasLength(1024));
    expect(ids.every(pattern.hasMatch), isTrue);
  });
}
