import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:transition/transition.dart';

import 'package:sdb_trainer/pages/exercise/exercise_done.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/userpreference.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/repository/exercises_repository.dart';
import 'package:sdb_trainer/repository/history_repository.dart';
import 'package:sdb_trainer/repository/workout_repository.dart';
import 'package:sdb_trainer/src/model/exercisesdata.dart' as catalog;
import 'package:sdb_trainer/src/model/historydata.dart' as history;
import 'package:sdb_trainer/src/model/workoutdata.dart' as workout;
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/account_upload.dart' show WriteRejected;
import 'package:sdb_trainer/src/utils/alerts.dart';
import 'package:sdb_trainer/src/utils/util.dart';

enum WorkoutFinishEntry { app, exercise, plan, startButton }

// Only this run's first confirmed finish is allowed to send its history POST.
final _finishing = Expando<_WorkoutFinish>();
typedef _Document = ({int epoch, String email, String kind, int id});
class _DocumentWrites {
  int version = 0;
  Future<bool>? pending;
  bool uncertain = false;
}

final _writes = <_Document, _DocumentWrites>{};

typedef _Send = Future<void> Function(
  bool waited,
  void Function(bool) settle,
  bool Function() latest,
);

Future<void> _writeOnce(_Document document, _Send send) async {
  _writes.removeWhere((key, _) => !AccountSessions.platform.current(key.epoch));
  final writes = _writes.putIfAbsent(document, _DocumentWrites.new);
  final previous = writes.pending;
  final version = ++writes.version;
  final receipt = Completer<bool>();
  writes.pending = receipt.future;
  // A legacy override may return before its delegated GET publishes. Only a
  // later writer to this document supersedes that read.
  bool latest() => version == writes.version;
  void settle(bool known) {
    if (receipt.isCompleted) return;
    if (!known && AccountSessions.platform.current(document.epoch)) writes.uncertain = true;
    receipt.complete(known);
  }

  try {
    if (previous != null) await previous;
    if (writes.uncertain || !AccountSessions.platform.current(document.epoch)) {
      settle(false);
      return;
    }
    await send(previous != null, settle, latest);
    settle(true);
  } finally {
    // An unclassified failure before the response is ambiguous. A failure in
    // a subsequent GET cannot invalidate an already received PUT response.
    settle(false);
    if (latest()) writes.pending = null;
  }
}

// Compare JSON values without treating map-key order or int/double notation as
// changes. Sequence order, field presence and individual set values matter.
bool _same(Object? a, Object? b) {
  if (a is List && b is List) {
    return a.length == b.length && a.indexed.every((e) => _same(e.$2, b[e.$1]));
  }
  if (a is Map && b is Map) {
    return a.length == b.length && a.keys.every((k) => b.containsKey(k) && _same(a[k], b[k]));
  }
  return a == b;
}

Object? _nested(Object? body) => body is String ? jsonDecode(body) : body;

class _ProgressRoute extends DialogRoute<void> {
  _ProgressRoute(BuildContext context)
    : super(context: context, builder: (_) => showsimpleAlerts(layer: 5, rindex: -1, eindex: 1));

  Route<dynamic>? previous;

  @override
  void didChangePrevious(Route<dynamic>? previousRoute) {
    super.didChangePrevious(previousRoute);
    previous = previousRoute;
  }
}

mixin WorkoutRecording<T extends StatefulWidget> on State<T> {
  List<history.Exercises> exerciseList = [];
  WorkoutFinishEntry get workoutEntry;
  int get workoutIndex;

  void modifyExercise(double newonerm, dynamic exname) {
    final data = context.read<ExercisesdataProvider>().exercisesdata as catalog.Exercisesdata;
    final index = data.exercises.indexWhere((item) => item.name == exname);
    data.exercises[index].onerm = newonerm;
  }

  void recordExercise() => _recordStandalone(this, workoutEntry == WorkoutFinishEntry.plan);
}

void recordAppProgram(WorkoutRecording<StatefulWidget> page) => _recordStandalone(page, true);

void _recordStandalone(WorkoutRecording<StatefulWidget> page, bool program) {
  final context = page.context;
  final entry = page.workoutEntry;
  final users = context.read<UserdataProvider>();
  final exercises = context.read<ExercisesdataProvider>();
  final document = exercises.exercisesdata as catalog.Exercisesdata;
  final routines = context.read<WorkoutdataProvider>().workoutdata as workout.Routinedata;
  final email = users.userdata.email as String;
  final epoch = AccountSessions.platform.epoch;
  bool owner() =>
      users.ownsSession(epoch) &&
      exercises.ownsSession(epoch) &&
      users.userdata?.email == email &&
      document.user_email == email &&
      routines.user_email == email;
  if (!owner()) return;
  _recordExercises(
    routines.routinedatas[page.workoutIndex],
    document,
    entry,
    program,
    page.modifyExercise,
    page.exerciseList,
  );
  final account = AccountSessions.platform.active().then<SessionSnapshot?>(
    (snapshot) => snapshot,
    onError: (Object _, StackTrace _) => null,
  );
  Future<bool> active() async {
    final session = await account;
    return session != null &&
        session.email == email &&
        await AccountSessions.platform.stillActive(session) &&
        owner();
  }

  void feedback(String message) {
    if (owner() && page.mounted && ModalRoute.of(page.context)?.isCurrent == true) {
      showToast(message);
    }
  }

  unawaited(
    _writeExercises(
      exercises,
      document,
      entry,
      epoch,
      email,
      owner,
      active,
      feedback,
      verifyBeforeSend: true,
    ),
  );
}

void _recordExercises(
  workout.Routinedatas target,
  catalog.Exercisesdata catalogDocument,
  WorkoutFinishEntry entry,
  bool program,
  void Function(double, dynamic) updateMaximum,
  List<history.Exercises> records,
) {
  final List source;
  if (program) {
    final program = target.exercises.first as workout.Program;
    source = program.plans[program.progress].exercises;
  } else {
    source = target.exercises;
  }
  for (final exercise in source) {
    final index = catalogDocument.exercises.indexWhere((item) => item.name == exercise.name);
    final definition = catalogDocument.exercises[index];
    final selected = <workout.Sets>[];
    var maximum = 0.0;
    for (final set in exercise.sets as List<workout.Sets>) {
      if (!(set.ischecked as bool) || (entry == WorkoutFinishEntry.app && set.weight == 0)) {
        continue;
      }
      selected.add(set);
      final value = set.reps == 1 ? set.weight : set.weight * (1 + set.reps / 30);
      if (value > maximum) maximum = value;
    }
    if (selected.isNotEmpty) {
      records.add(
        history.Exercises(
          name: exercise.name,
          sets: selected,
          onerm: maximum,
          goal: definition.goal,
          date: DateTime.now().toString().substring(0, 10),
          isCardio: definition.category == '유산소',
        ),
      );
    }
    if (maximum > definition.onerm!) updateMaximum(maximum, exercise.name);
  }
}

Future<void> _writeExercises(
  ExercisesdataProvider catalogProvider,
  catalog.Exercisesdata catalogDocument,
  WorkoutFinishEntry entry,
  int epoch,
  String email,
  bool Function() owner,
  Future<bool> Function() active,
  void Function(String) feedback, {
  bool verifyBeforeSend = false,
}) {
  final catalogBase = jsonEncode(catalogDocument.exercises);
  final exerciseWrite = catalogDocument.exercises
      .map(
        (item) => catalog.Exercises(
          name: item.name,
          onerm: item.onerm,
          goal: item.goal,
          custom: item.custom,
          target: item.target == null ? null : jsonDecode(jsonEncode(item.target)) as List,
          category: item.category,
          image: item.image,
          note: item.note,
        ),
      )
      .toList();
  final key = (epoch: epoch, email: email, kind: 'exercise', id: 0);
  bool sameCatalog() {
    final current = catalogProvider.exercisesdata;
    return owner() &&
        current is catalog.Exercisesdata &&
        current.user_email == email &&
        current.id == catalogDocument.id &&
        jsonEncode(current.exercises) == catalogBase;
  }

  return _writeOnce(key, (waited, settle, latest) async {
    if (((waited || verifyBeforeSend) && !await active()) || !sameCatalog()) return;
    int? status;
    try {
      final result = await ExerciseEdit.forFinish(
        (value) => status = value,
        user_email: email,
        exercises: exerciseWrite,
      ).editExercise();
      if (result['user_email'] != email ||
          (result.containsKey('id') && result['id'] != catalogDocument.id) ||
          (result.containsKey('modified_number') && result['modified_number'] != 0) ||
          !_same(_nested(result['exercises']), jsonDecode(catalogBase))) {
        settle(false);
        if (await active() && sameCatalog()) feedback('입력을 확인해주세요');
        return;
      }
    } catch (_) {
      settle(WriteRejected.confirmed(status));
      rethrow;
    }
    settle(true);
    if (await active() && sameCatalog() && latest()) {
      feedback('수정 완료');
      if (entry != WorkoutFinishEntry.exercise) {
        await catalogProvider.refreshAfterFinish(email, active, () => latest() && sameCatalog());
      }
    }
  });
}

Future<void> confirmWorkoutFinish(WorkoutRecording<StatefulWidget> page) async {
  final context = page.context;
  final entry = page.workoutEntry;
  final index = page.workoutIndex;
  final timer = context.read<RoutineTimeProvider>();
  final run = timer.activeWorkout;
  final route = ModalRoute.of(context);
  final document = context.read<WorkoutdataProvider>().workoutdata;
  if (run == null ||
      _finishing[run] != null ||
      timer.nowonrindex != index ||
      route == null ||
      document is! workout.Routinedata ||
      index < 0 ||
      index >= document.routinedatas.length) {
    return;
  }
  final finish = _WorkoutFinish(page, context, route, entry, index, run, document);
  if (!finish.foreground || !finish.sameTarget) return;
  _finishing[run] = finish;
  try {
    if (!await finish.captureAccount() ||
        !context.mounted ||
        !finish.foreground ||
        !finish.sameTarget) {
      return;
    }
    final response = await showDialog<bool>(
      context: context,
      builder: (_) => showsimpleAlerts(layer: 5, rindex: -1, eindex: -1),
    );
    if (response == true) await finish.submit();
  } finally {
    finish.release();
  }
}

class _WorkoutFinish {
  _WorkoutFinish(
    this.page,
    this.origin,
    this.route,
    this.entry,
    this.index,
    this.run,
    this.document,
  ) : users = origin.read<UserdataProvider>(),
      histories = origin.read<HistorydataProvider>(),
      workouts = origin.read<WorkoutdataProvider>(),
      catalogProvider = origin.read<ExercisesdataProvider>(),
      timer = origin.read<RoutineTimeProvider>(),
      prefs = origin.read<PrefsProvider>(),
      target = document.routinedatas[index],
      targetBase = jsonEncode(document.routinedatas[index]),
      epoch = AccountSessions.platform.epoch,
      email = document.user_email,
      navigator = Navigator.of(origin),
      root = Navigator.of(origin, rootNavigator: true) {
    generation = timer.workoutGeneration;
    draft = page.exerciseList;
    draftBase = jsonEncode(draft);
  }

  final WorkoutRecording<StatefulWidget> page;
  late List<history.Exercises> draft;
  late String draftBase;
  bool get ownsDraft => identical(page.exerciseList, draft) && jsonEncode(draft) == draftBase;
  final BuildContext origin;
  final ModalRoute<dynamic> route;
  final NavigatorState navigator, root;
  final UserdataProvider users;
  final HistorydataProvider histories;
  final WorkoutdataProvider workouts;
  final ExercisesdataProvider catalogProvider;
  final RoutineTimeProvider timer;
  final PrefsProvider prefs;
  final WorkoutFinishEntry entry;
  final int index, epoch;
  final Object run;
  late final int generation;
  bool get sameRun => identical(timer.timer1, run) && timer.workoutGeneration == generation;
  final String email;
  final workout.Routinedata document;
  final workout.Routinedatas target;
  String targetBase;
  late final String workoutBase, name;
  late final int recordCount, elapsed, preferenceVersion;
  late final SessionSnapshot session;
  late final HistoryPost post;
  late final catalog.Exercisesdata catalogDocument;
  _ProgressRoute? progress;
  bool originFeedback = false;
  bool get appIsForeground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  late final bool program =
      entry == WorkoutFinishEntry.plan || (entry == WorkoutFinishEntry.app && target.mode == 1);

  bool get owner {
    if (!AccountSessions.platform.current(epoch) ||
        users.userdata?.email != email ||
        !users.ownsSession(epoch) ||
        !histories.ownsSession(epoch) ||
        !workouts.ownsSession(epoch) ||
        !catalogProvider.ownsSession(epoch)) {
      return false;
    }
    if (!origin.mounted || !route.isActive) return true;
    return identical(origin.read<UserdataProvider>(), users) &&
        identical(origin.read<HistorydataProvider>(), histories) &&
        identical(origin.read<WorkoutdataProvider>(), workouts) &&
        identical(origin.read<ExercisesdataProvider>(), catalogProvider) &&
        identical(origin.read<RoutineTimeProvider>(), timer) &&
        identical(origin.read<PrefsProvider>(), prefs);
  }

  bool get sameTarget {
    final current = workouts.workoutdata;
    return owner &&
        sameRun &&
        ownsDraft &&
        timer.isstarted &&
        timer.nowonrindex == index &&
        current is workout.Routinedata &&
        current.id == document.id &&
        current.user_email == email &&
        index < current.routinedatas.length &&
        identical(current.routinedatas[index], target) &&
        jsonEncode(target) == targetBase;
  }

  bool get foreground => _visibleWith(null);

  bool _visibleWith(Route<dynamic>? overlay) {
    if (!origin.mounted ||
        !route.isActive ||
        !navigator.mounted ||
        !root.mounted ||
        !appIsForeground ||
        !Visibility.of(origin) ||
        !identical(ModalRoute.of(origin), route)) {
      return false;
    }
    if (overlay != null && !overlay.isCurrent) return false;
    ModalRoute<dynamic>? current = route;
    while (current != null) {
      final parent = current.navigator;
      if (parent == null) return false;
      if (overlay != null && identical(overlay.navigator, parent)) {
        if (overlay is _ProgressRoute && !identical(overlay.previous, current)) return false;
      } else if (!current.isCurrent) {
        return false;
      }
      current = ModalRoute.of(parent.context);
    }
    return true;
  }

  Future<bool> captureAccount() async {
    try {
      session = await AccountSessions.platform.active();
      return session.email == email && owner;
    } on StateError {
      return false;
    }
  }

  Future<bool> active() async =>
      owner && await AccountSessions.platform.stillActive(session) && owner;

  void feedback(String message) {
    if (!owner || !sameRun || !ownsDraft || timer.routineNewRecord != recordCount) return;
    if (timer.isstarted && !sameTarget) return;
    final overlay = progress ?? summaryRoute;
    if ((overlay != null || originFeedback) && _visibleWith(overlay)) showToast(message);
  }

  Route<dynamic>? summaryRoute;

  void release() {
    if (identical(_finishing[run], this)) _finishing[run] = null;
  }

  Future<void> submit() async {
    if (!sameTarget || !foreground || timer.activeWorkout != run) return;
    if (!await active() || !sameTarget || !foreground || timer.activeWorkout != run) return;
    final catalogData = catalogProvider.exercisesdata;
    if (catalogData is! catalog.Exercisesdata || catalogData.user_email != email) return;
    catalogDocument = catalogData;
    name = target.name;
    recordCount = timer.routineNewRecord;
    elapsed = timer.routineTime;
    preferenceVersion = LastRoutinePreference.version;
    workoutBase = jsonEncode(document.routinedatas);
    final collected = <history.Exercises>[];
    _recordExercises(
      target,
      catalogDocument,
      entry,
      program,
      page.modifyExercise,
      collected,
    );
    // Published draft, immutable request and mutable routine have different
    // lifetimes. Preserve a caller-held previous draft when rebuilding a retry.
    if (draft.isNotEmpty) page.exerciseList = draft = [];
    draft.addAll(collected.map(copyStatisticsExercise));
    draftBase = jsonEncode(draft);
    final exercises = collected.map(copyStatisticsExercise).toList();
    post = HistoryPost(
      user_email: email,
      exercises: exercises,
      new_record: recordCount,
      workout_time: elapsed,
      nickname: users.userdata.nickname,
    );

    if (exercises.isNotEmpty) {
      if (!origin.mounted || !foreground) return;
      progress = _ProgressRoute(origin);
      root.push(progress!);
    }
    final effects = <Future<void>>[
      _writeExercises(
        catalogProvider,
        catalogDocument,
        entry,
        epoch,
        email,
        () => owner,
        active,
        feedback,
      ),
    ];
    if (exercises.isEmpty) {
      originFeedback = true;
      if (entry == WorkoutFinishEntry.plan) effects.add(_writeWorkout(independent: true));
      effects.add(timer.finishWorkout(run, index, () => sameTarget));
    } else {
      effects.add(_completeHistory().whenComplete(release));
      if (entry == WorkoutFinishEntry.plan) effects.add(_writeWorkout(independent: true));
    }
    await Future.wait(effects);
  }

  bool _closeProgress() {
    final dialog = progress;
    progress = null;
    if (dialog == null || !root.mounted || !dialog.isActive || dialog.navigator != root) {
      return false;
    }
    final wasCurrent = _visibleWith(dialog);
    root.removeRoute(dialog);
    return wasCurrent && foreground;
  }

  Future<void> _completeHistory() async {
    bool present = false;
    late final Map<String, dynamic> data;
    try {
      data = await post.postHistory();
      if (!await active()) return;
    } finally {
      present = _closeProgress();
    }
    if (data['user_email'] == null) {
      originFeedback = present;
      if (sameTarget) feedback('입력을 확인해주세요');
      return;
    }
    if (data['user_email'] != email ||
        data['id'] is! int ||
        (data['id'] as int) <= 0 ||
        data['nickname'] != post.nickname ||
        data['new_record'] != recordCount ||
        data['workout_time'] != elapsed ||
        !_same(_nested(data['exercises']), jsonDecode(jsonEncode(post.exercises)))) {
      return;
    }
    final row = history.SDBdata.fromJson(data);
    final refresh = histories.refreshAfterFinish(active);
    final actions = <Future<void>>[];
    if (sameTarget && timer.activeWorkout == run && timer.routineNewRecord == recordCount) {
      if (present && foreground) {
        final next = Transition(
          child: ExerciseDone(exerciseList: post.exercises, routinetime: elapsed, sdbdata: row),
          transitionEffect: TransitionEffect.RIGHT_TO_LEFT,
        );
        summaryRoute = next;
        navigator.push(next);
      }
      if (entry != WorkoutFinishEntry.plan) {
        final current = workouts.workoutdata as workout.Routinedata;
        final canSend = jsonEncode(current.routinedatas) == workoutBase;
        if (!program) {
          for (final exercise in target.exercises) {
            for (final set in exercise.sets as List<workout.Sets>) {
              set.ischecked = false;
            }
          }
          targetBase = jsonEncode(target);
        }
        if (canSend) {
          actions.add(
            _writeWorkout(independent: false, expected: jsonEncode(current.routinedatas)),
          );
        }
      }
      bool eligible() => sameTarget && timer.routineNewRecord == recordCount;
      bool preferenceEligible() => owner && sameRun && (eligible() || !timer.isstarted);
      actions.add(
        LastRoutinePreference.forFinish(
          preferenceVersion,
          preferenceEligible,
          () => entry == WorkoutFinishEntry.app ? timer.getprefs(name) : prefs.lastplan(name),
        ),
      );
      actions.add(timer.finishWorkout(run, index, eligible));
      if (ownsDraft) {
        page.exerciseList = draft = [];
        draftBase = jsonEncode(draft);
      }
    }
    await Future.wait([refresh, ...actions]);
  }

  Future<void> _writeWorkout({required bool independent, String? expected}) {
    final key = (epoch: epoch, email: email, kind: 'workout', id: document.id);
    bool sameDocument(String base) {
      final current = workouts.workoutdata;
      return owner &&
          current is workout.Routinedata &&
          current.id == document.id &&
          current.user_email == email &&
          jsonEncode(current.routinedatas) == base;
    }

    return _writeOnce(key, (waited, settle, latest) async {
      if ((waited && !await active()) ||
          !sameDocument(expected ?? workoutBase) ||
          !sameRun ||
          !ownsDraft ||
          !identical(workouts.workoutdata.routinedatas[index], target) ||
          timer.routineNewRecord != recordCount) {
        return;
      }
      final current = workouts.workoutdata as workout.Routinedata;
      final intended = jsonEncode(current.routinedatas);
      int? status;
      try {
        final result = await WorkoutEdit.forFinish(
          (value) => status = value,
          id: document.id,
          user_email: email,
          routinedatas: current.routinedatas,
        ).editWorkout();
        if (result['user_email'] != email ||
            result['id'] != document.id ||
            !_same(_nested(result['routinedatas']), jsonDecode(intended))) {
          settle(false);
          if (await active() && sameDocument(intended)) feedback('입력을 확인해주세요');
          return;
        }
      } catch (_) {
        settle(WriteRejected.confirmed(status));
        rethrow;
      }
      settle(true);
      if (await active() && latest()) {
        // EachPlan recalculates unchecked program weights when its own timer
        // stops. A confirmed PUT still belongs to that foreground completion.
        if (entry != WorkoutFinishEntry.exercise &&
            (sameDocument(intended) || (independent && sameRun && !timer.isstarted))) {
          feedback(program ? 'done!' : '완료');
        }
        if (entry == WorkoutFinishEntry.app && program && sameDocument(intended)) {
          await workouts.refreshAfterFinish(
            email,
            active,
            () => latest() && sameDocument(intended),
          );
        }
      }
    });
  }
}
