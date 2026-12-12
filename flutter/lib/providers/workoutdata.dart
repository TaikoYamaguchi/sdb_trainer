import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/repository/workout_repository.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';

class WorkoutdataProvider extends AccountDataNotifier {
  dynamic _workoutdata;
  List<Exercises>? backupdata;
  dynamic get workoutdata => _workoutdata;

  dynamic getdata() {
    final epoch = sessionEpoch;
    RoutineRepository.loadRoutinedata().then((value) {
      if (!accepts(epoch)) return;
      _workoutdata = value;
      notifyListeners();
    });
  }

  Future<void> _refreshAfterFinish(String email, Future<bool> Function() confirmOwner, bool Function() eligible) async {
    final epoch = sessionEpoch;
    final value = await RoutineRepository.loadRoutinedata();
    if (!await confirmOwner() || !accepts(epoch) || value.user_email != email || !eligible()) return;
    _workoutdata = value;
    notifyListeners();
  }

  dynamic getdatawbu() {
    final epoch = sessionEpoch;
    RoutineRepository.loadRoutinedata().then((value) {
      if (!accepts(epoch)) return;
      _workoutdata = value;
      notifyListeners();
    });
  }

  dynamic boolcheck(dynamic rindex, dynamic eindex, dynamic sindex, dynamic newvalue) {
    _workoutdata.routinedatas[rindex].exercises[eindex].sets[sindex].ischecked =
        newvalue;
    notifyListeners();
  }

  dynamic boolplancheck(dynamic rindex, dynamic eindex, dynamic sindex, dynamic progressDay, dynamic newvalue) {
    _workoutdata.routinedatas[rindex].exercises[0].plans[progressDay]
        .exercises[eindex].sets[sindex].ischecked = newvalue;
    notifyListeners();
  }

  dynamic planboolcheck(dynamic rindex, dynamic eindex, dynamic sindex, dynamic newvalue) {
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .sets[sindex]
        .ischecked = newvalue;
    notifyListeners();
  }

  dynamic weightcheck(dynamic rindex, dynamic eindex, dynamic sindex, dynamic newvalue) {
    _workoutdata.routinedatas[rindex].exercises[eindex].sets[sindex].weight =
        newvalue;
    notifyListeners();
  }

  dynamic plansetcheck(dynamic rindex, dynamic eindex, dynamic sindex, dynamic newWeightRatio, dynamic newWeight, dynamic newReps) {
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .sets[sindex]
        .weight = newWeight;
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .sets[sindex]
        .reps = newReps;
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .sets[sindex]
        .index = newWeightRatio;
    notifyListeners();
  }

  dynamic repscheck(dynamic rindex, dynamic eindex, dynamic sindex, dynamic newvalue) {
    _workoutdata.routinedatas[rindex].exercises[eindex].sets[sindex].reps =
        newvalue;
    notifyListeners();
  }

  dynamic resttimecheck(dynamic rindex, dynamic eindex, dynamic newvalue) {
    _workoutdata.routinedatas[rindex].exercises[eindex].rest = newvalue;
    notifyListeners();
  }

  dynamic restPlanTime(dynamic rindex, dynamic progress, dynamic newvalue) {
    _workoutdata.routinedatas[rindex].exercises[0].plans[progress].exercises[0]
        .rest = newvalue;
    notifyListeners();
  }

  dynamic setsminus(dynamic rindex, dynamic eindex) {
    _workoutdata.routinedatas[rindex].exercises[eindex].sets.removeLast();
    notifyListeners();
  }

  dynamic plansetsminus(dynamic rindex, dynamic eindex) {
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .sets
        .removeLast();
    notifyListeners();
  }

  dynamic setsminusIndex(dynamic rindex, dynamic eindex, dynamic index) {
    _workoutdata.routinedatas[rindex].exercises[eindex].sets.removeAt(index);
    notifyListeners();
  }

  dynamic removeroutineAt(dynamic rindex) {
    _workoutdata.routinedatas.removeAt(rindex);
    notifyListeners();
  }

  dynamic insertroutineAt(dynamic rindex, dynamic data) {
    _workoutdata.routinedatas.insert(rindex, data);
    notifyListeners();
  }

  dynamic addroutine(dynamic routine) {
    _workoutdata.routinedatas.add(routine);
    notifyListeners();
  }

  dynamic removeexAt(dynamic rindex, dynamic eindex) {
    _workoutdata.routinedatas[rindex].exercises.removeAt(eindex);
    notifyListeners();
  }

  dynamic planremoveexAt(dynamic rindex) {
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises
        .removeLast();
    notifyListeners();
  }

  dynamic addexAt(dynamic rindex, dynamic ex) {
    _workoutdata.routinedatas[rindex].exercises.add(ex);
    notifyListeners();
  }

  dynamic addplanAt(dynamic rindex, dynamic ex) {
    _workoutdata.routinedatas[rindex].exercises[0].plans.insert(
        _workoutdata.routinedatas[rindex].exercises[0].progress + 1, ex);
    notifyListeners();
  }

  dynamic removeplanAt(dynamic rindex) {
    _workoutdata.routinedatas[rindex].exercises[0].plans
        .removeAt(_workoutdata.routinedatas[rindex].exercises[0].progress);
    notifyListeners();
  }

  dynamic setplanprogress(dynamic rindex, dynamic progress) {
    _workoutdata.routinedatas[rindex].exercises[0].progress = progress;
    debugPrintSynchronously('$progress');
    notifyListeners();
  }

  dynamic planaddexAt(dynamic rindex, dynamic ex) {
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises
        .add(ex);
    notifyListeners();
  }

  dynamic planchangeexnameAt(dynamic rindex, dynamic eindex, dynamic change) {
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .name = change;

    notifyListeners();
  }

  dynamic planchangeexrefnameAt(dynamic rindex, dynamic eindex, dynamic change) {
    _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .ref_name = change;
    notifyListeners();
  }

  dynamic namechange(dynamic rindex, dynamic newname) {
    _workoutdata.routinedatas[rindex].name = newname;
    notifyListeners();
  }

  dynamic dataBU(dynamic rindex) {
    backupdata = List.from(_workoutdata.routinedatas[rindex].exercises);
  }

  dynamic changebudata(dynamic rindex) {
    _workoutdata.routinedatas[rindex].exercises = backupdata;
    notifyListeners();
  }

  dynamic setsplus(dynamic rindex, dynamic eindex, dynamic lastset) {
    _workoutdata.routinedatas[rindex].exercises[eindex].sets.add(Sets(
        index: 0.0,
        weight: lastset.weight,
        reps: lastset.reps,
        ischecked: false));
    notifyListeners();
  }

  dynamic plansetsplus(dynamic rindex, dynamic eindex) {
    var curExSets = _workoutdata
        .routinedatas[rindex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rindex].exercises[0].progress]
        .exercises[eindex]
        .sets;
    if (curExSets.isEmpty) {
      curExSets.add(Sets(index: 40, weight: 5, reps: 12, ischecked: false));
    } else {
      curExSets.add(Sets(
          index: curExSets.last.index,
          weight: curExSets.last.weight,
          reps: curExSets.last.reps,
          ischecked: false));
    }
    notifyListeners();
  }

  dynamic planSetsCheck(dynamic rIndex, dynamic eIndex, dynamic onerm) {
    List<Sets> curExSets = _workoutdata
        .routinedatas[rIndex]
        .exercises[0]
        .plans[_workoutdata.routinedatas[rIndex].exercises[0].progress]
        .exercises[eIndex]
        .sets;
    for (Sets set in curExSets) {
      if (onerm != 0) {
        if (set.ischecked == false) {
          set.weight =
              (onerm / (1 + set.reps / 30) * set.index / 100 / 0.5).floor() *
                  0.5;
        }
      } else {
        if (set.ischecked == false) {
          set.weight = 5;
        }
      }
    }
  }
}

extension FinishedRoutineRefresh on WorkoutdataProvider {
  Future<void> refreshAfterFinish(String email, Future<bool> Function() confirmOwner, bool Function() eligible) =>
      _refreshAfterFinish(email, confirmOwner, eligible);
}
