// Included only in the allowlisted minimum-API checkout.
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/pages/login/login.dart';

class LocalCancelHosts extends ServerHosts {
  @override
  final String kauth = 'supero-u2-auth.invalid';
}

bool initialRestoreFinished = false;
int observedCancellations = 0;

void recordLabLoginReady() {
  initialRestoreFinished = true;
  print('U2_KAKAO_LOGIN_READY');
}

void recordLabCancellation(Object error) {
  if (error is! KakaoAuthException || error.error != AuthErrorCause.accessDenied) {
    print('U2_KAKAO_CANCEL_FAILED expected access_denied, received ${error.runtimeType}');
    return;
  }
  print('U2_KAKAO_TYPED_ACCESS_DENIED');
  if (++observedCancellations != 1) throw StateError('Duplicate provider cancellation');
}

Future<void> exerciseLabCancellation() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
  try {
    final reply = await (await client.getUrl(Uri.parse('http://127.0.0.1:19127/lab'))).close();
    final scenario = jsonDecode(await utf8.decodeStream(reply));
    if (scenario['isolation'] != 'u2-api30-loopback') throw StateError('Unexpected lab');
    if (scenario['mode'] != 'kakao-cancel') return;
    var launched = false;
    var sawLogin = false;
    var sawButton = false;
    for (var attempt = 0; attempt < 100; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      IconButton? button;
      var login = false;
      void visit(Element element) {
        final widget = element.widget;
        if (widget is LoginPage) login = true;
        if (widget is IconButton && widget.icon is Image) {
          final image = (widget.icon as Image).image;
          if (image is AssetImage && image.assetName == 'assets/svg/kakao.png') button = widget;
        }
        element.visitChildren(visit);
      }
      final root = WidgetsBinding.instance.rootElement;
      if (root == null) continue;
      visit(root);
      sawLogin |= login;
      sawButton |= button != null;
      if (!launched && initialRestoreFinished && login && button?.onPressed != null) {
        launched = true;
        print('U2_KAKAO_BUTTON_PRESSED');
        button!.onPressed!();
      }
      if (launched && login && observedCancellations == 1) {
        const storage = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
        final state = await storage.invokeMapMethod('sessionSnapshot', {});
        if (state?['state'] != 'empty' || state?['generation'] != 0) throw StateError('Account changed');
        print('U2_KAKAO_CANCEL_PASS');
        return;
      }
    }
    throw StateError('Cancellation incomplete: login=$sawLogin button=$sawButton '
        'ready=$initialRestoreFinished pressed=$launched cancelCount=$observedCancellations');
  } catch (error) {
    print('U2_KAKAO_CANCEL_FAILED $error');
  } finally {
    client.close();
  }
}
