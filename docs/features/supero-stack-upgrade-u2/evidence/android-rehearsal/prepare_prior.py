"""Build the isolated old application paths from named blobs of the U1 merge."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import sys

BASE = "b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f"
repo, target = (Path(s).resolve() for s in sys.argv[1:])
if (target / "lib/main.dart").exists() and not (target / "android/app/build.gradle.kts").is_file():
    raise SystemExit("Expected an isolated Flutter template")
inputs = {}
deltas = {}

def read(path):
    data = subprocess.check_output(["git", "-C", str(repo), "show", f"{BASE}:flutter/{path}"])
    inputs[path] = hashlib.sha256(data).hexdigest()
    return data

def put(path, data, before=None):
    dest=target/path
    dest.parent.mkdir(parents=True, exist_ok=True)
    if isinstance(data,str):
        data=data.encode()
    dest.write_bytes(data)
    if before:
        deltas[path]=before

def section(s, begin, end):
    return s[s.index(begin):s.index(end,s.index(begin))]

lock=read('pubspec.lock').decode()
def version(package):
    return re.search(r'^  '+package+r':\n(?:(?:    .*|      .*)\n)*?    version: "([^"]+)"',lock,re.M)[1]
direct=['flutter_secure_storage','flutter_local_notifications','http','just_the_tooltip']
assert version('flutter_secure_storage') == '10.0.0'
assert version('flutter_local_notifications') == '21.0.0'
manifest="""name: sdb_trainer
publish_to: none
version: 1.5.9+121
environment:
  sdk: '>=3.10.0 <4.0.0'
dependencies:
  flutter:
    sdk: flutter
"""
for dep in direct:
    manifest+=f'  {dep}: {version(dep)}\n'
put('pubspec.yaml',manifest+'flutter:\n  uses-material-design: true\n')
# Reproduce the isolated, resolved prior native graph without consulting the legacy chart declaration.
put('pubspec.lock', Path(__file__).with_name('prior.pubspec.lock').read_bytes())
for path in ['lib/src/model/workoutdata.dart','lib/repository/workout_repository.dart',
             'lib/providers/workoutdata.dart','lib/providers/themeMode.dart','lib/providers/loginState.dart','lib/providers/bodystate.dart']:
    put(path,read(path))
usr=read('lib/repository/user_repository.dart').decode()
put('lib/repository/user_repository.dart',"""import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sdb_trainer/localhost.dart';
"""+section(usr,'class UserLogin {','class UserLoginKakao')+section(usr,'class UserLogOut {','class UserEdit'),
    'Retain UserLogin and UserLogOut verbatim. Omit unrelated repository methods and their plugin imports.')
put('lib/localhost.dart',"""class LocalHost {
  static String getLocalHost() => 'http://127.0.0.1:19127';
}
""")
notification=read('lib/src/utils/notification.dart').decode().replace('notifications.initialize(initializationSettings)','notifications.initialize(settings: initializationSettings)').replace("0, '운동이 진행 중 이에요', \"알림은 운동 종료시 사라져요!\", platformChannelSpecifics,","id: 0, title: '운동이 진행 중 이에요', body: \"알림은 운동 종료시 사라져요!\", notificationDetails: platformChannelSpecifics,").replace('Plugin.cancel(0)','Plugin.cancel(id: 0)')
put('lib/src/utils/notification.dart',notification,'Use named parameters required by the actual locked 21.0.0 plugin. Preserve channel, details, timer ID and icon.')
fcm=read('lib/src/utils/firebase_fcm.dart').decode()
constants=section(fcm,'  const AndroidNotificationChannel channel','  await FirebaseMessaging.instance.setForeground')
create=section(fcm,'  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin','  await flutterLocalNotificationsPlugin.initialize')
put('lib/src/utils/foreground_channel.dart',"""import 'package:flutter_local_notifications/flutter_local_notifications.dart';
Future<void> createPriorForegroundChannel() async {
"""+constants+create+"}\n",'Retain foreground channel declaration and real native create call. Omit FCM network and unsupported Darwin callback.')
login=read('lib/pages/login/login.dart').decode()
restore=section(login,'  Future<void> _storageLoginCheck(context)','  void _storageInitialExerciseCheck')
home=section(login,'  void _storageInitialExerciseCheck','  void initialProviderGet')
# Return futures for callbacks that the original screens fire and forget; await
# only in the runner so the result is sampled after the application writes.
restore=restore.replace('_userProvider.getdata(storageToken).then','await _userProvider.getdata(storageToken).then')
home=home.replace('void _storageInitialExerciseCheck','Future<void> _storageInitialExerciseCheck')
put('lib/prior_restore.dart',"""import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'providers/loginState.dart';
import 'providers/bodystate.dart';
import 'providers/workoutdata.dart';

class PriorRestore {
  final _loginState=LoginPageProvider(), _bodyStater=BodyStater();
  final _userProvider=_FixtureAccount();
  final _workout=WorkoutdataProvider();
  final Map<String,String> namechange={};
  List homeExercises=[];
  Future<bool> restore() async {
    await _storageLoginCheck(null);
    return _loginState.isLogin && _bodyStater.bodystate==1;
  }
  Future<void> readExercisePreferences() => _storageInitialExerciseCheck(this);
  void putHomeExList(List list){homeExercises=List.of(list);}
  void initialProviderGet(context, token) { _workout.getdata(); }
  void _testSetUserId(String _) {}
  void fcmSetting() {}
  void showToast(String _) {}
"""+restore+home+"""}
class _FixtureAccount {
  final userdata=(is_active:true,);
  Future<bool> getdata(String token) async => token=='synthetic-session-7';
}
""",'Retain prior secure reads/deletes, login/body providers and home-list serialization. Stub account response, FCM and analytics. Await the restored account check and preferences writer in the rehearsal.')
for path in ['android/app/src/main/res/drawable/launch_background.xml','android/app/src/main/res/drawable/ic_launcher.png',
             'android/app/src/main/res/drawable/ic_stat_supero.png']:
    put(path,read(path))
put("android/app/src/main/res/raw/supero_notification_keep.xml",
    '<?xml version="1.0" encoding="utf-8"?>\n<resources xmlns:tools="http://schemas.android.com/tools"\n    tools:keep="@drawable/ic_stat_supero,@drawable/launch_background,@mipmap/ic_launcher" />\n',
    "Retain notification icons referenced by Dart name in a shrunk release.")
gradle=target/'android/app/build.gradle.kts'
s=gradle.read_text().replace('compileOptions {','compileOptions {\n        isCoreLibraryDesugaringEnabled = true').replace('    buildTypes {','''    signingConfigs {
        create("rehearsal") {
            storeFile = file(requireNotNull(System.getenv("U2_TEST_KEYSTORE")))
            storePassword = "u2-local-rehearsal"
            keyAlias = "u2-rehearsal"
            keyPassword = "u2-local-rehearsal"
        }
    }

    buildTypes {''').replace('signingConfigs.getByName("debug")','signingConfigs.getByName("rehearsal")')
gradle.write_text(s+'\ndependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5") }\n')
manifest_path=target/'android/app/src/main/AndroidManifest.xml'
s=manifest_path.read_text().replace('<application','<uses-permission android:name="android.permission.INTERNET" />\n    <application android:allowBackup="false" android:fullBackupContent="false" android:networkSecurityConfig="@xml/rehearsal_network"')
manifest_path.write_text(s)
put('android/app/src/main/res/xml/rehearsal_network.xml','''<network-security-config>
  <base-config cleartextTrafficPermitted="false"/>
  <domain-config cleartextTrafficPermitted="true"><domain includeSubdomains="false">127.0.0.1</domain></domain-config>
</network-security-config>''')
put('lib/main.dart',Path(__file__).with_name('prior_main.dart').read_bytes())
put('prior-inputs.json',json.dumps({'git':BASE,'sha256':inputs,'deltas':deltas},indent=2)+'\n')
