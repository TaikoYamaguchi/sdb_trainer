// Test projection only. This observer is identical in the affected and repaired APK.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/repository/workout_repository.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';

Future<void> observeForward(Element app, String stage, HttpClient client) async {
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const account = 'prior7@example.invalid';
  final session = await channel.invokeMapMethod('sessionSnapshot', {});
  final theme = app.read<ThemeProvider>();
  final workout = app.read<WorkoutdataProvider>().workoutdata as Routinedata;
  final user = app.read<UserdataProvider>().userdata;
  final response = await (await client.getUrl(Uri.parse('http://127.0.0.1:19127/lab/marker'))).close();
  final marker = jsonDecode(await utf8.decodeStream(response)) as String;
  if (!RegExp(r'^u9-[0-9a-f]{16}$').hasMatch(marker) ||
      user?.email != account || workout.user_email != account ||
      await appStorage.read(key: 'sdb_email') != account ||
      session?['generation'] != 1 || session?['state'] != 'active' ||
      await appStorage.read(key: 'sdb_theme') != 'dark' ||
      await appStorage.read(key: 'sdb_HomeExList') != '["바벨 스쿼트","바벨 데드리프트","바벨 벤치 프레스"]') {
    throw StateError('Retained account, generation or settings differ');
  }
  final routine = workout.routinedatas.single;
  final weight = routine.exercises.single.sets[1].weight;
  if (stage == 'forward-write') {
    if (routine.name != 'Lab exercise order' || weight != 52 ||
        await theme.getUserFontsize() != 0.9) {
      throw StateError('Expected the prior state before the candidate edit');
    }
    await theme.setUserFontsize(1.1);
    routine.name = marker;
    await WorkoutEdit(user_email: account, id: workout.id, routinedatas: workout.routinedatas).editWorkout();
  } else if (routine.name != marker || weight != 52) {
    throw StateError('Cold workout provider differs from the acknowledged write');
  }
  final saved = await RoutineRepository.loadRoutinedata();
  if (saved.id != workout.id || saved.user_email != account || saved.routinedatas.single.name != marker ||
      await appStorage.read(key: 'sdb_fontSize') != '1.1' || await theme.getUserFontsize() != 1.1) {
    throw StateError('Independent reread of workout or encrypted setting failed');
  }
  print('U9_FORWARD_PASS $stage account=$account generation=1 font=1.1 marker=$marker id=${saved.id} weight=$weight');
}
