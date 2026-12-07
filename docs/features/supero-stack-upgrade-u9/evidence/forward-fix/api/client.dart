// This process runs in the predecessor API's container network namespace.
import 'dart:convert';
import 'dart:io';
import 'package:sdb_trainer/repository/workout_repository.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';

void require(bool ok, String reason) {
  if (!ok) throw StateError(reason);
}

Future<void> main(List<String> args) async {
  final account = Platform.environment['FIXTURE_ACCOUNT']!;
  require(RegExp(r'^u9-(cbc|gcm)-[a-f0-9]{12}@example\.invalid$').hasMatch(account), 'unrecognized fixture account');
  final operation = args[0];
  final expectedName = args[1];
  final expectedWeight = double.parse(args[2]);
  final expectedId = int.parse(args[3]);
  if (operation == 'create') {
    final routine = Routinedatas(name: expectedName, mode: 0, routine_time: 135, exercises: [
      Exercises(name: 'fixture', rest: 30, isCardio: false, sets: [
        Sets(index: 0, weight: expectedWeight, reps: 8, ischecked: true)
      ])
    ]);
    final ack = await WorkoutPost(user_email: account, routinedatas: [routine]).postWorkout();
    require(ack['user_email'] == account && (ack['id'] as int) > 0, 'create acknowledgement');
  } else if (operation == 'edit') {
    final old = await RoutineRepository.loadRoutinedata();
    require(old.id == expectedId && old.user_email == account &&
        old.routinedatas.single.name == 'original-$account' &&
        old.routinedatas.single.exercises.single.sets.single.weight == 52, 'pre-edit state');
    old.routinedatas.single.name = expectedName;
    old.routinedatas.single.exercises.single.sets.single.weight = expectedWeight;
    final ack = await WorkoutEdit(user_email: account, id: old.id, routinedatas: old.routinedatas).editWorkout();
    require(ack['id'] == expectedId && ack['user_email'] == account, 'edit acknowledgement');
  } else {
    require(operation == 'read', 'unknown operation');
  }
  final saved = await RoutineRepository.loadRoutinedata();
  final routine = saved.routinedatas.single;
  final exercise = routine.exercises.single;
  final set = exercise.sets.single;
  require(saved.id > 0 && (expectedId == 0 || saved.id == expectedId) &&
      saved.user_email == account && routine.name == expectedName && routine.routine_time == 135 &&
      routine.mode == 0 && exercise.name == 'fixture' && exercise.rest == 30 && exercise.isCardio == false &&
      set.index == 0 && set.weight == expectedWeight && set.reps == 8 && set.ischecked == true,
      'unexpected workout readback');
  print(jsonEncode({'operation': operation, 'account': account, 'id': saved.id,
      'name': routine.name, 'weight': set.weight}));
}
