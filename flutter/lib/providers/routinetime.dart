import 'dart:async';

import 'package:sdb_trainer/providers/userpreference.dart' show LastRoutinePreference;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/src/utils/notification.dart';

class RoutineTimeProvider extends ChangeNotifier {
  int _routineTime = 0;
  int _routineNewRecord = 0;
  int get routineNewRecord => _routineNewRecord;
  int _timetosubstract = 0;
  int get routineTime => _routineTime;
  int _changetime = 0;
  int get changetime => _changetime;
  int _timeron = 0;
  int get timeron => _timeron;
  int _nowonrindex = -1;
  int get nowonrindex => _nowonrindex;
  int _nowoneindex = -1;
  int get nowoneindex => _nowoneindex;

  Timer? timer1;

  bool _isstarted = false;
  bool get isstarted => _isstarted;
  bool _userest = false;
  bool get userest => _userest;
  String restbutton = 'Rest Timer off';
  Color _restbuttoncolor = const Color(0xFF717171);
  Color get restbuttoncolor => _restbuttoncolor;
  String _routineButton = '운동 시작 하기';
  String get routineButton => _routineButton;
  Color _buttoncolor = const Color(0xff7a28cb);
  Color get buttoncolor => _buttoncolor;
  DateTime _starttime = DateTime(2022, 08, 06, 10, 30);
  DateTime _timerstarttime = DateTime(2022, 08, 06, 10, 30);

  dynamic _prefs;

  dynamic nowoneindexupdate(dynamic value) {
    _nowoneindex = value;
    notifyListeners();
  }

  dynamic newRoutineUpdate() {
    _routineNewRecord = _routineNewRecord + 1;
    notifyListeners();
  }

  dynamic getinfo() {
    notifyListeners();
  }

  Future<void> getrest() async {
    _prefs = await SharedPreferences.getInstance();
    _userest = _prefs.getBool('userest') ?? false;
    notifyListeners();
  }

  dynamic setrest() async {
    _prefs = await SharedPreferences.getInstance();
    await _prefs.setBool('userest', _userest);
  }

  dynamic restcheck() {
    _userest
        ? [
            _userest = !_userest,
            setrest(),
            restbutton = 'Rest Timer off',
            _restbuttoncolor = const Color(0xFF717171),
          ]
        : [
            _userest = !_userest,
            setrest(),
            restbutton = 'Rest Timer on',
            _restbuttoncolor = Colors.white,
          ];

    notifyListeners();
  }

  dynamic resttimecheck(dynamic resttime) {
    _changetime = resttime;
    notifyListeners();
  }

  dynamic resettimer(dynamic resttime) {
    _timeron = resttime;
    _timetosubstract = resttime;
    _timerstarttime = DateTime.now();
    notifyListeners();
  }

  dynamic addRestTime(int addedTime) {
    _timeron = _timeron + addedTime;
    _timerstarttime = _timerstarttime.add(Duration(seconds: addedTime));
    notifyListeners();
  }

  dynamic getstarttime() async {
    _starttime = await Future<DateTime>.value(DateTime.now());
    return _starttime;
  }

  dynamic getprefs(dynamic value) => LastRoutinePreference.write(value);

  // The storage keys and notification ID are shared by all provider instances.
  // Finish an earlier durable change before another instance writes its start.
  static Future<void>? _storageChange;
  Future<void> _inStorageOrder(Future<void> Function() action) {
    final previous = _storageChange;
    final result = previous == null ? action() : previous.then((_) => action(),
        onError: (Object _, StackTrace _) => action());
    _storageChange = result;
    return result.whenComplete(() {
      if (identical(_storageChange, result)) _storageChange = null;
    });
  }

  bool _notificationPending = false;

  Future<void> _showChronometer() async {
    _notificationPending = true;
    await showNotificationWithChronometer(_starttime);
    _notificationPending = false;
  }

  Future<void> routinecheck(dynamic rindex) {
    final state = _transitions[this] ??= _TimerTransitions();
    final changing = state.change;
    if (changing != null) return changing;
    final intent = Zone.current[_finishTimer] as _TimerFinish?;
    final stop = identical(intent?.provider, this) ? intent : null;
    if (stop == null) state.generation++;
    return state.change = _inStorageOrder(() => _changeRoutine(rindex, mayStop: stop?.eligible))
        .whenComplete(() { state.change = null; });
  }

  Future<void> _changeRoutine(int rindex, {bool Function()? mayStop}) async {
    if (mayStop != null && (!_isstarted || !mayStop())) return;
    const storage = appStorage;
    if (!_isstarted) {
      if (await storage.read(key: 'sdb_timer_cancel_pending') == 'true') {
        await cancelNotificationWithChronometer();
        await storage.delete(key: 'sdb_timer_cancel_pending');
      }
      _starttime = DateTime.now();
      await storage.write(key: "sdb_startTime", value: _starttime.toString());
      await storage.write(key: "sdb_initialEx", value: "");
      await storage.write(key: "sdb_initialRindex", value: rindex.toString());
      await storage.write(key: "sdb_isStart", value: "true");
      int counter = 10001;
      timer1 = Timer.periodic(const Duration(seconds: 1), (timer) {
        _routineTime = DateTime.now().difference(_starttime).inSeconds;
        _timeron =
            _timetosubstract -
            DateTime.now().difference(_timerstarttime).inSeconds;
        if (_timeron == 0 && _userest) {
          Vibration.vibrate(
            pattern: [500, 1000, 500, 2000],
            intensities: [1, 255],
          );
        }
        counter--;
        notifyListeners();
        if (counter == 0) {
          timer.cancel();
          _routineTime = 0;
        }
      });
      _routineNewRecord = 0;
      _nowoneindex = 0;
      _routineButton = '운동 종료 하기';
      _buttoncolor = const Color(0xFffc60a8);
      _isstarted = true;
      _nowonrindex = rindex;
      notifyListeners();
      await _showChronometer();
    } else {
      // The stop intent survives a crash between local state and native tray cleanup.
      await storage.write(key: 'sdb_timer_cancel_pending', value: 'true');
      await storage.write(key: "sdb_isStart", value: "false");
      await storage.write(key: "sdb_startTime", value: "");
      await storage.write(key: "sdb_initialEx", value: "");
      await storage.write(key: "sdb_initialRindex", value: "");
      timer1!.cancel();
      _notificationPending = false;
      _routineTime = 0;
      _timeron = 0;
      _routineButton = '운동 시작 하기';
      _nowoneindex = -1;
      _nowonrindex = -1;
      _buttoncolor = const Color(0xff7a28cb);
      _isstarted = false;
      try {
        await cancelNotificationWithChronometer();
        await storage.delete(key: 'sdb_timer_cancel_pending');
      } finally {
        notifyListeners();
      }
    }
  }

  Future<void> routineInitialCheck() {
    final state = _transitions[this] ??= _TimerTransitions();
    final changing = state.change;
    if (changing != null) return changing;
    return state.restore ??= _inStorageOrder(_restoreRoutine).whenComplete(() { state.restore = null; });
  }

  Future<void> _restoreRoutine() async {
    if (timer1?.isActive == true) {
      if (_notificationPending) await _showChronometer();
      return;
    }
    const storage = appStorage;
    final pendingStop = await storage.read(key: 'sdb_timer_cancel_pending') == 'true';
    if (pendingStop) {
      await storage.write(key: 'sdb_isStart', value: 'false');
      await cancelNotificationWithChronometer();
      await storage.delete(key: 'sdb_timer_cancel_pending');
      return;
    }
    String? isInitialStart = await storage.read(key: "sdb_isStart");
    String? isInitialTime = await storage.read(key: "sdb_startTime");
    String? initialRindex = await storage.read(key: "sdb_initialRindex");

    if (isInitialStart == "true") {
      final started = DateTime.tryParse(isInitialTime ?? '');
      final index = int.tryParse(initialRindex ?? '');
      if (started == null || index == null) {
        throw const FormatException('Incomplete routine');
      }
      if (timer1?.isActive == true) return;
      _starttime = started;
      int counter = 10001;
      resettimer(0);
      timer1 = Timer.periodic(const Duration(seconds: 1), (timer) {
        _routineTime = DateTime.now().difference(_starttime).inSeconds;
        _timeron =
            _timetosubstract -
            DateTime.now().difference(_timerstarttime).inSeconds;
        if (_timeron == 0 && _userest) {
          Vibration.vibrate(
            pattern: [500, 1000, 500, 2000],
            intensities: [1, 255],
          );
        }
        counter--;
        notifyListeners();
        if (counter == 0) {
          timer.cancel();
          _routineTime = 0;
        }
      });
      _routineButton = '운동 종료 하기';
      _buttoncolor = const Color(0xFffc60a8);
      _isstarted = true;
      _nowonrindex = index;
      notifyListeners();
      await _showChronometer();
    }
  }

  @override
  void dispose() {
    timer1?.cancel();
    super.dispose();
  }
}

class _TimerTransitions {
  int generation = 0;
  Future<void>? change;
  Future<void>? restore;
}

final _transitions = Expando<_TimerTransitions>();
final _finishTimer = Object();
typedef _TimerFinish = ({RoutineTimeProvider provider, bool Function() eligible});

extension WorkoutTimerLifetime on RoutineTimeProvider {
  Object? get activeWorkout {
    final state = _transitions[this];
    return isstarted && state?.change == null && state?.restore == null ? timer1 : null;
  }

  int get workoutGeneration => _transitions[this]?.generation ?? 0;

  Future<void> finishWorkout(Object run, int index, bool Function() eligible) {
    bool mayStop() => identical(timer1, run) && isstarted && nowonrindex == index && eligible();
    if (!identical(activeWorkout, run) || !mayStop()) return Future.value();
    final _TimerFinish intent = (provider: this, eligible: mayStop);
    return runZoned(() => routinecheck(index), zoneValues: {_finishTimer: intent});
  }
}
