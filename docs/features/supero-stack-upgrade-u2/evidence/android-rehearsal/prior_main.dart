import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sdb_trainer/prior_restore.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:sdb_trainer/repository/workout_repository.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';
import 'package:sdb_trainer/src/utils/foreground_channel.dart';
import 'package:sdb_trainer/src/utils/notification.dart';

const account = 'prior7@example.invalid';
void check(bool condition, String reason) {
  if (!condition) throw StateError(reason);
}
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    final hello = await (await client.getUrl(Uri.parse('http://127.0.0.1:19127/lab'))).close();
    check(hello.statusCode == 200, 'loopback fixture absent');
    final scenario = jsonDecode(await hello.transform(utf8.decoder).join());
    check(scenario['isolation'] == 'u2-api30-loopback', 'unexpected fixture');
    client.close();
    const expected = {
        'sdb_email': account,
        'sdb_token': 'synthetic-session-7',
        'sdb_fontSize': '0.9',
        'sdb_theme': 'dark',
        'sdb_HomeExList': '["바벨 스쿼트","바벨 데드리프트","바벨 벤치 프레스"]',
      };
    const probe = MethodChannel('supero.lab/prior-reader');
    if (scenario['mode']=='u1-historical-update') {
      print('U2_HISTORICAL_FORMAT ${await probe.invokeMethod<String>('format','intermediate-before')}');
    }
    if (scenario['mode'] == 'prior-cold') {
      print('U2_HISTORICAL_FORMAT ${await probe.invokeMethod<String>('format','old-cold')}');
      final observed = await const MethodChannel('supero.lab/prior-reader')
          .invokeMethod<String>('compare', expected);
      const expectedFormat = String.fromEnvironment('U2_PRIOR_FORMAT');
      check(expectedFormat.isNotEmpty && observed == '$expectedFormat:5', 'prior format/readback');
      print('U2_LAB_READER_PASS $observed');
    }
    await initLocalNotificationPlugin();
    await createPriorForegroundChannel();
    final theme = ThemeProvider();
    final restore = PriorRestore();
    if (scenario['mode'] == 'seed') {
      final session = await UserLogin(userEmail: account, password: 'synthetic').loginUser();
      check(session['access_token'] == 'synthetic-session-7', 'prior exchange');
      final workout = Routinedatas(name: 'Lab exercise order', mode: 0, routine_time: 135, exercises: [
        Exercises(name:'가상 운동', rest:30, isCardio:false, sets:[
          Sets(index:0,weight:66,reps:6,ischecked:true),
          Sets(index:1,weight:52,reps:8,ischecked:false)])]);
      await WorkoutPost(user_email:account,routinedatas:[workout]).postWorkout();
      await theme.setUserTheme('dark');
      await theme.setUserFontsize(0.9);
      await restore.readExercisePreferences();
      check(restore.homeExercises.length==3, 'prior preference path');
      await showNotificationWithChronometer(DateTime.now());
    } else {
      check(scenario['mode']=='prior-cold' || scenario['mode']=='u1-historical-update','unknown scenario');
    }
    check(await restore.restore(), 'prior cold session');
    check(await theme.getUserTheme()=='dark', 'prior theme');
    final provider = WorkoutdataProvider();
    final ready=Completer<void>();
    provider.addListener(() => ready.complete());
    provider.getdata();
    await ready.future.timeout(const Duration(seconds:10));
    final routine=provider.workoutdata.routinedatas.single;
    check(routine.name=='Lab exercise order' && routine.exercises.single.sets[1].weight==52, 'prior workout');
    const storage=FlutterSecureStorage();
    check(await storage.read(key:'sdb_email')==account, 'prior account');
    check(await storage.read(key:'sdb_HomeExList')=='["바벨 스쿼트","바벨 데드리프트","바벨 벤치 프레스"]', 'prior sentinel');
    if (scenario['mode']=='u1-historical-update') {
      print('U2_HISTORICAL_FORMAT ${await probe.invokeMethod<String>('format','intermediate-after')}');
      final real = await storage.readAll();
      check(expected.entries.every((entry) => real[entry.key]==entry.value), 'Historical 10.0.0 cannot read full prior set');
      print('U2_HISTORICAL_STOCK_READ_PASS ${expected.length}');
      final observed = await const MethodChannel('supero.lab/prior-reader').invokeMethod<String>('compare', expected);
      check(observed == 'GCM:5' || observed == 'CBC:5','Intermediate source cannot read all five records');
      print('U2_HISTORICAL_READER_PASS $observed');
    }
    print('U2_LAB_PRIOR_PASS ${scenario['mode']}');
    runApp(const MaterialApp(home:Scaffold(body:Text('Prior session and workout restored'))));
  } catch (e) {
    print('U2_LAB_PRIOR_FAILED ${e.runtimeType} $e');
    runApp(const MaterialApp(home:Scaffold(body:Text('Prior rehearsal failed'))));
  }
}
