import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/repository/exercises_repository.dart';

class ExercisesdataProvider extends AccountDataNotifier {
  dynamic _exercisesdata;
  dynamic get exercisesdata => _exercisesdata;
  dynamic _testdata;
  dynamic get testdata => _testdata;
  dynamic _testdataS;
  dynamic get testdata_s => _testdataS;
  dynamic _testdataF1;
  dynamic get testdata_f1 => _testdataF1;
  dynamic _testdataF2;
  dynamic get testdata_f2 => _testdataF2;
  int _filtmenu = 1;
  dynamic get filtmenu => _filtmenu;
  dynamic _exercisesdatas;
  dynamic get exercisesdatas => _exercisesdatas;
  dynamic _homeExList;
  dynamic get homeExList => _homeExList;
  List<String> _tags = ['All'];
  dynamic get tags => _tags;
  List<String> _tags2 = ['All'];
  dynamic get tags2 => _tags2;

  List<String> options2 = [
    'All',
    '바벨',
    '덤벨',
    '머신',
    '맨몸',
    '유산소',
    '기타',
  ];
  List<String> options = [
    'All',
    '가슴',
    '삼두',
    '등',
    '이두',
    '어깨',
    '다리',
    '복근',
    '유산소',
    '전완근',
    '둔근',
    '기타',
  ];

  dynamic getdata() async {
    final epoch = sessionEpoch;
    await ExercisesRepository.loadExercisesdata().then((value) {
      if (!accepts(epoch)) return;
      _exercisesdata = value;
      notifyListeners();
    });
  }

  Future<void> _refreshAfterFinish(String email, Future<bool> Function() confirmOwner, bool Function() eligible) async {
    final epoch = sessionEpoch;
    final value = await ExercisesRepository.loadExercisesdata();
    if (!await confirmOwner() || !accepts(epoch) || value.user_email != email || !eligible()) return;
    _exercisesdata = value;
    notifyListeners();
  }

  dynamic getdata_all() async {
    final epoch = sessionEpoch;
    await ExercisesRepository.loadExercisesdataAll().then((value) {
      if (!accepts(epoch)) return;
      _exercisesdatas = value;
      notifyListeners();
    });
  }

  dynamic putOnermValue(int index, double onerm) {
    _exercisesdata.exercises[index].onerm = onerm;
    notifyListeners();
  }

  dynamic putOnermGoalValue(int index, double onerm, double goal) {
    _exercisesdata.exercises[index].onerm = onerm;
    _exercisesdata.exercises[index].goal = goal;
    notifyListeners();
  }

  dynamic addExdata(dynamic exercise) {
    _exercisesdata.exercises.add(exercise);
    notifyListeners();
  }

  dynamic removeExdata(dynamic ueindex) {
    _exercisesdata.exercises.removeAt(ueindex);
    notifyListeners();
  }

  dynamic putHomeExList(dynamic exList) {
    _homeExList = exList;
    notifyListeners();
  }

  dynamic removeHomeExList(dynamic index) {
    _homeExList.removeAt(index);
    notifyListeners();
  }

  dynamic insertHomeExList(dynamic index, dynamic item) {
    _homeExList.insert(index, item);
    notifyListeners();
  }

  dynamic addHomeExList(dynamic item) {
    _homeExList.add(item);
    notifyListeners();
  }

  dynamic settags(dynamic item) {
    _tags = item;
    notifyListeners();
  }

  dynamic resettags() {
    _tags = ['All'];
    _tags2 = ['All'];
    notifyListeners();
  }

  dynamic settags2(dynamic item) {
    _tags2 = item;
    notifyListeners();
  }

  dynamic inittestdata() {
    _testdata = _exercisesdata.exercises;
    _testdataS = _exercisesdata.exercises;
    _testdataF1 = _exercisesdata.exercises;
    _testdataF2 = _exercisesdata.exercises;
    notifyListeners();
  }

  dynamic settestdata(dynamic data) {
    _testdata = data;
    notifyListeners();
  }

  dynamic settestdata_d() {
    _testdata = _testdata
        .toSet()
        .intersection(_exercisesdata.exercises.toSet())
        .toList();
    notifyListeners();
  }

  dynamic settestdata_s(dynamic data) {
    _testdataS = data;
    var commonElements = [_testdataS, _testdataF1, _testdataF2].fold<Set>(
        [_testdataS, _testdataF1, _testdataF2].first.toSet(),
        (a, b) => a.intersection(b.toSet()));
    settestdata(commonElements.toList());
  }

  dynamic settestdata_f1(dynamic data) {
    _testdataF1 = data;
    var commonElements = [_testdataS, _testdataF1, _testdataF2].fold<Set>(
        [_testdataS, _testdataF1, _testdataF2].first.toSet(),
        (a, b) => a.intersection(b.toSet()));

    debugPrintSynchronously('$commonElements');
    settestdata(commonElements.toList());
  }

  dynamic settestdata_f2(dynamic data) {
    _testdataF2 = data;
    var commonElements = [_testdataS, _testdataF1, _testdataF2].fold<Set>(
        [_testdataS, _testdataF1, _testdataF2].first.toSet(),
        (a, b) => a.intersection(b.toSet()));
    settestdata(commonElements.toList());
  }

  dynamic settesttotal(dynamic data, dynamic data1, dynamic data2) {
    _testdataS = data;
    _testdataF1 = data1;
    _testdataF2 = data2;
    var commonElements = [_testdataS, _testdataF1, _testdataF2].fold<Set>(
        [_testdataS, _testdataF1, _testdataF2].first.toSet(),
        (a, b) => a.intersection(b.toSet()));
    settestdata(commonElements.toList());
  }

  dynamic setfiltmenu(dynamic num) {
    _filtmenu = num;
    notifyListeners();
  }
}

extension WorkoutCatalogRefresh on ExercisesdataProvider {
  Future<void> refreshAfterFinish(String email, Future<bool> Function() confirmOwner, bool Function() eligible) =>
      _refreshAfterFinish(email, confirmOwner, eligible);
}
