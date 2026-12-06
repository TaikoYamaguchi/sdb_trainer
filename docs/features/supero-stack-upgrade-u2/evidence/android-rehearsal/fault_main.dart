import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const storage = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError:false, migrateOnAlgorithmChange:false));
const email = 'prior7@example.invalid';
const token = 'synthetic-session-7';

void require(bool okay, String reason) { if (!okay) throw StateError(reason); }
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final client = HttpClient();
    final response = await (await client.getUrl(Uri.parse('http://127.0.0.1:19127/lab'))).close();
    final control = jsonDecode(await utf8.decodeStream(response));
    client.close();
    require(control['isolation'] == 'u2-api30-loopback','Unexpected receiver');
    final fields = (control['mode'] as String).split('/');
    require(fields.length == 3, 'Unexpected fault scenario');
    final site = fields[0], operation = fields[1], expected = fields[2];
    if (site != 'none') await channel.invokeMethod('armLabFault', {'site':site});
    final before = await channel.invokeMapMethod('sessionSnapshot',{});
    require(before?['state'] == expected, 'Unexpected recovered authority');
    require(await storage.read(key:'sdb_theme') == 'dark', 'Theme lost');
    require(await storage.read(key:'sdb_fontSize') == '0.9', 'Font lost');
    require(await storage.read(key:'sdb_HomeExList') == '["바벨 스쿼트","바벨 데드리프트","바벨 벤치 프레스"]', 'Home exercises lost');
    if (operation == 'activate' || operation == 'revoke') {
      final arguments = <String,Object>{'generation':before!['generation'] as int,
        if (operation=='activate') 'email':email, if (operation=='activate') 'token':token};
      try {
        await channel.invokeMapMethod(operation=='activate'?'activateSession':'revokeSession',arguments);
        require(site == 'none','Fault did not interrupt the operation');
      } on PlatformException catch (error) {
        if (!{'precommit-error','commit-false-old','commit-false-new','sync-error'}.contains(site) ||
            error.code!='storage_unavailable') rethrow;
        try {
          await channel.invokeMapMethod('sessionSnapshot', {});
          throw StateError('Same-process storage opened without a durable acknowledgement');
        } on PlatformException catch (closed) {
          require(closed.code=='storage_unavailable','Unexpected quarantine error');
        }
        print('U2_LAB_FAULT_PASS ${control['mode']}');
        return;
      }
    } else {
      require(operation=='inspect','Unknown operation');
      final visible = before!['state']=='active';
      require(await storage.read(key:'sdb_token') == (visible ? token : null), 'Unexpected visible token');
      require(await storage.read(key:'sdb_email') == (visible ? email : null), 'Unexpected visible email');
    }
    print('U2_LAB_FAULT_PASS ${control['mode']}');
    runApp(const MaterialApp(home: Text('Synthetic fault recovery verified')));
  } catch(error) {
    print('U2_LAB_FAULT_FAILED $error');
    runApp(const MaterialApp(home: Text('Synthetic fault check failed')));
  }
}
