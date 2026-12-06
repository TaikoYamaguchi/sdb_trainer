"""Assemble the Android compile-only application checkout without production input files."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from xml.etree import ElementTree as ET

root = Path.cwd().resolve()
revision = sys.argv[1]
if root.name != 'product-checkout' or not re.fullmatch('[0-9a-f]{40}', revision):
    raise SystemExit('Expected a disposable checkout and full Git revision')
if (root / 'flutter').exists():
    raise SystemExit('Build inputs already exist')
paths = subprocess.check_output(['git', 'ls-tree', '-r', '--name-only', revision, '--', 'flutter', 'third_party/flutter_secure_storage']).decode().splitlines()
allowed = ('flutter/assets/', 'flutter/lib/', 'flutter/android/', 'flutter/fonts/', 'flutter/test/', 'flutter/tool/', 'third_party/flutter_secure_storage/')
exact = {'flutter/pubspec.yaml','flutter/pubspec.lock','flutter/analysis_options.yaml','flutter/.flutter-version'}
prefix = ('flutter/lib/localhost','flutter/lib/firebase_options','flutter/android/app/google-services','flutter/android/app/local.properties')
blocked = {'.jks','.keystore','.p12','.p8','.pem','.key','.env','.der','.aar'}
picked = [p for p in paths if (p in exact or p.startswith(allowed))
          and not p.startswith(prefix) and Path(p).suffix.lower() not in blocked and
          Path(p).name not in {'key.properties','signing.properties','secrets.properties','.env','google-services.json'}]
subprocess.run(['git','restore','--source='+revision,'--worktree','--pathspec-from-file=-','--pathspec-file-nul'],input=b'\0'.join(p.encode() for p in picked)+b'\0',check=True)

app = root / 'flutter'
package = 'com.tk_lck.supero'
project, sender = 'demo-supero-u2', '770000000007'
app_id = f'1:{sender}:android:0000000000000000000007'
test_key = 'AIza' + '0'*35
kakao = '0'*31+'7'
demo_ads = 'ca-app-pub-3940256099942544~3347511713'
demo_banner = 'ca-app-pub-3940256099942544/6300978111'
google = {'project_info': {'project_number':sender,'project_id':project,'storage_bucket':project+'.invalid'},
          'client':[{'client_info':{'mobilesdk_app_id':app_id,'android_client_info':{'package_name':package}},
                     'api_key':[{'current_key':test_key}]}],'configuration_version':'1'}
(app/'android/app/google-services.json').write_text(json.dumps(google))
(app/'lib/firebase_options.dart').write_text(f"""import 'package:firebase_core/firebase_core.dart';
class InvalidLabConfiguration implements Exception {{}}
class DefaultFirebaseOptions {{
  static const expected = FirebaseOptions(apiKey: '{test_key}', appId: '{app_id}',
    messagingSenderId: '{sender}', projectId: '{project}');
  static FirebaseOptions? currentPlatform = expected;
  static int nativeInitializations = 0;

  static Future<void> initialize(FirebaseOptions? options) async {{
    if (options == null || options.apiKey != expected.apiKey || options.appId != expected.appId ||
        options.messagingSenderId != expected.messagingSenderId || options.projectId != expected.projectId) {{
      throw InvalidLabConfiguration();
    }}
    nativeInitializations++;
    await Firebase.initializeApp(options: options);
  }}

  static Future<void> checkRejections(Future<void> Function() startup,
      Future<void> Function() background) async {{
    final before = nativeInitializations;
    var rejections = 0;
    try {{
      for (final invalid in [null, expected.copyWith(projectId: 'demo-unrelated')]) {{
        currentPlatform = invalid;
        for (final initialize in [startup, background]) {{
          try {{
            await initialize();
          }} on InvalidLabConfiguration {{
            rejections++;
            continue;
          }}
          throw StateError('Invalid lab Firebase options accepted');
        }}
      }}
      if (rejections != 4 || nativeInitializations != before) throw StateError('Provider preflight failed');
      print('U2_PROVIDER_REJECTIONS 4 native_calls=0');
    }} finally {{
      currentPlatform = expected;
    }}
  }}
}}
""")
(app/'lib/localhost.dart').write_text("class LocalHost { static String getLocalHost() => 'http://127.0.0.1:19127'; }\n")
main = app/'lib/main.dart'
s,count = re.subn(r'''(KakaoSdk\.init\(nativeAppKey:\s*)["'][^"']+["']''', lambda m:m[1]+repr(kakao),main.read_text())
if count != 1 or s.count('Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)') != 2:
    raise SystemExit('Unexpected Dart provider initialization')
# Guard each real initialization site before entering a native provider. On a fresh
# launch exercise both main startup and the real background callback with invalid inputs.
s = s.replace('Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)',
              'DefaultFirebaseOptions.initialize(DefaultFirebaseOptions.currentPlatform)')
startup = '  await initializeAppServices();'
if s.count(startup) != 1: raise SystemExit('Unexpected main bootstrap')
s = s.replace(startup, """  await DefaultFirebaseOptions.checkRejections(initializeAppServices,
      () => _firebaseMessagingBackgroundHandler(const RemoteMessage(messageId: 'synthetic-invalid')));
""" + startup)
# Exercise the AOT callback that was actually registered in this application.
anchor = 'FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);'
if s.count(anchor) != 1: raise SystemExit('Unexpected background registration')
s = s.replace(anchor, anchor + """
    final callback = PluginUtilities.getCallbackHandle(_firebaseMessagingBackgroundHandler);
    if (callback == null || PluginUtilities.getCallbackFromHandle(callback) != _firebaseMessagingBackgroundHandler) {
      throw StateError('Unresolved release background handler');
    }
    await _firebaseMessagingBackgroundHandler(const RemoteMessage(messageId: 'synthetic-local'));
    print('U2_CALLBACK_RESOLVED');""")
s = "import 'dart:ui' show PluginUtilities;\n"+s
# The fresh-install target has no account and exercises no OAuth, messaging token or ad requests.
# Disable the analytics navigation observer even with collection disabled in the manifest.
anchor = 'navigatorObservers: <NavigatorObserver>[MyApp.observer],'
if s.count(anchor)!=1: raise SystemExit('Unexpected analytics observer')
s = s.replace(anchor, 'navigatorObservers: const <NavigatorObserver>[],')
# In the update variant use a separate observer and the same disposable signer as the prior.
if os.environ.get('U2_PRODUCT_UPDATE') == '1':
    lab = root/'docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal'
    login = app/'lib/pages/login/login.dart'
    analytics_call = 'await FirebaseAnalytics.instance.setUserId(id: user.email);'
    if login.read_text().count(analytics_call) != 1: raise SystemExit('Unexpected analytics identity boundary')
    login.write_text(login.read_text().replace(analytics_call, "if (user.email != 'prior7@example.invalid') throw StateError('Unexpected test identity');"))
    (app/'lib/u2_product_probe.dart').write_bytes((lab/'product_probe.dart').read_bytes())
    s = "import 'u2_product_probe.dart';\nimport 'package:shared_preferences/shared_preferences.dart';\n" + s
    start = '  runApp('
    if s.count(start) != 1: raise SystemExit('Unexpected application root')
    s = s.replace(start, "  await (await SharedPreferences.getInstance()).setBool('FCM_ENABLED',false);\n  observeUpdate();\n"+start)
    build = app/'android/app/build.gradle'
    gradle = build.read_text()
    if gradle.count('    buildTypes {') != 1: raise SystemExit('Unexpected application build types')
    gradle = gradle.replace('    buildTypes {', """    signingConfigs {
        rehearsal {
            storeFile file(System.getenv('U2_TEST_KEYSTORE'))
            storePassword 'u2-local-rehearsal'
            keyAlias 'u2-rehearsal'
            keyPassword 'u2-local-rehearsal'
        }
    }
    buildTypes {""").replace('signingConfig signingConfigs.debug', 'signingConfig signingConfigs.rehearsal')
    build.write_text(gradle)
else:
    # The test-only authorization origin resolves to a denial-only Android Activity.
    # No external host, browser, token exchange or real account is used.
    lab = root/'docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal'
    (app/'lib/u2_product_cancel.dart').write_bytes((lab/'product_cancel.dart').read_bytes())
    activity = app/'android/app/src/main/kotlin/com/tk_lck/supero/ProductCancelActivity.kt'
    activity.write_bytes((lab/'ProductCancelActivity.kt').read_bytes())
    anchor = f"nativeAppKey: '{kakao}'"
    if s.count(anchor) != 1: raise SystemExit('Unexpected synthetic Kakao configuration')
    s = s.replace(anchor, anchor+', serviceHosts: LocalCancelHosts()')
    s = "import 'u2_product_cancel.dart';\n" + s.replace('  runApp(', '  exerciseLabCancellation();\n  runApp(')
    login = app/'lib/pages/login/login.dart'
    cancel = 'if (_kakaoCanceled(error)) return;'
    if login.read_text().count(cancel) != 1: raise SystemExit('Unexpected typed cancellation path')
    login_src = login.read_text()
    ready = 'if (mounted) await _storageLoginCheck();'
    error = "    } catch (_) {\n      if (mounted) showToast('로그인할 수 없습니다. 다시 시도해주세요.');"
    account = 'await UserApi.instance.loginWithKakaoAccount();'
    if login_src.count(ready) != 1 or login_src.count(error) != 1 or login_src.count(account) != 2:
        raise SystemExit('Unexpected login probe sites')
    login_src = login_src.replace(ready, 'if (mounted) { await _storageLoginCheck(); if (mounted) recordLabLoginReady(); }')
    login_src = login_src.replace(account, "print('U2_KAKAO_NATIVE_REQUEST'); " + account)
    login_src = login_src.replace(error, error.replace('catch (_) {', """catch (fault) {
      print('U2_KAKAO_LOGIN_ERROR type=${fault.runtimeType}');"""))
    login.write_text("import 'package:sdb_trainer/u2_product_cancel.dart';\n" +
                     login_src.replace(cancel,'if (_kakaoCanceled(error)) { recordLabCancellation(error); return; }'))
main.write_text(s)
ns = '{http://schemas.android.com/apk/res/android}'
manifest = app/'android/app/src/main/AndroidManifest.xml'
ET.register_namespace('android',ns[1:-1])
tree = ET.parse(manifest)
application = tree.getroot().find('application')
for name in ['firebase_analytics_collection_enabled','firebase_messaging_auto_init_enabled']:
    matches = [e for e in application.findall('meta-data') if e.get(ns+'name') == name]
    if len(matches)!=1 or matches[0].get(ns+'value') != 'false':
        raise SystemExit('Unexpected automatic provider initialization')
ads = next(e for e in application.findall('meta-data') if e.get(ns+'name') == 'com.google.android.gms.ads.APPLICATION_ID')
ads.set(ns+'value', demo_ads)
callbacks = [e for e in application.findall('.//data') if e.get(ns+'host')=='oauth']
if len(callbacks)!=1: raise SystemExit('Unexpected OAuth filters')
callbacks[0].set(ns+'scheme','kakao'+kakao)
if os.environ.get('U2_PRODUCT_UPDATE') != '1':
    stub = ET.SubElement(application,'activity',{ns+'name':'.ProductCancelActivity', ns+'exported':'true'})
    intent = ET.SubElement(stub,'intent-filter')
    ET.SubElement(intent,'action',{ns+'name':'android.intent.action.VIEW'})
    for category in ['DEFAULT','BROWSABLE']:
        ET.SubElement(intent,'category',{ns+'name':'android.intent.category.'+category})
    ET.SubElement(intent,'data',{ns+'scheme':'https',ns+'host':'supero-u2-auth.invalid',ns+'path':'/oauth/authorize'})
application.set(ns+'networkSecurityConfig','@xml/u2_rehearsal_network')
policy = app/'android/app/src/main/res/xml/u2_rehearsal_network.xml'
policy.parent.mkdir(exist_ok=True)
policy.write_text('<network-security-config><base-config cleartextTrafficPermitted="false"/><domain-config cleartextTrafficPermitted="true"><domain includeSubdomains="false">127.0.0.1</domain></domain-config></network-security-config>')
tree.write(manifest,encoding='utf-8',xml_declaration=True)
for src in (app/'lib').rglob('*.dart'):
    s = src.read_text()
    rep = re.sub(r'ca-app-pub-\d{16}/\d+',demo_banner,s)
    if rep != s: src.write_text(rep)
if not (app/'android/gradlew').is_file() or (app/'android/app/mykey.jks').exists():
    raise SystemExit('Invalid signing/build inputs')
# The unmodified application build selects the standard debug signing configuration.
# Both SDK and Gradle homes belong to this fresh runner process.
if os.environ.get('GITHUB_ACTIONS') == 'true' and not os.environ.get('RUNNER_TEMP'):
    raise SystemExit('Missing runner isolation')
if json.loads((app/'android/app/google-services.json').read_text()) != google:
    raise SystemExit('Native Firebase configuration differs from the synthetic identity')
print(f'Allowlisted {len(picked)} tracked inputs at {revision}; generated matched loopback-only compile configuration')
