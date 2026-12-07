import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/exercise/each_workout_search.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/famous.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';

class _ExerciseRows {
  final exercises = <dynamic>[];
}

class _Workout {
  final routinedatas = [_ExerciseRows()];
}

class _SearchProvider extends ExercisesdataProvider {
  int filterUpdates = 0;

  @override
  dynamic get exercisesdata => _ExerciseRows();

  @override
  dynamic get testdata => <dynamic>[];

  @override
  dynamic settestdata_s(dynamic value) {
    filterUpdates++;
  }
}

class _WorkoutProvider extends WorkoutdataProvider {
  final restored = <int>[];

  @override
  dynamic get workoutdata => _Workout();

  @override
  dynamic changebudata(dynamic index) {
    restored.add(index as int);
  }
}

enum _Action { confirm, dismiss, confirmAfterRemoval }

void main() {
  for (final action in _Action.values) {
    testWidgets('workout discard dialog: ${action.name}', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final workouts = _WorkoutProvider();
      final search = _SearchProvider();
      final visible = ValueNotifier(true);
      final navigation = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<WorkoutdataProvider>.value(value: workouts),
            ChangeNotifierProvider<ExercisesdataProvider>.value(value: search),
            ChangeNotifierProvider(create: (_) => UserdataProvider()),
            ChangeNotifierProvider(create: (_) => FamousdataProvider()),
            ChangeNotifierProvider(create: (_) => PopProvider()),
            ChangeNotifierProvider(create: (_) => RoutineTimeProvider()),
          ],
          child: MaterialApp(
            navigatorKey: navigation,
            theme: ThemeData(
              textTheme: Typography.material2021().englishLike.apply(
                fontFamily: 'Noto_Sans_KR',
                fontSizeFactor: 0.35,
              ),
            ),
            home: const Scaffold(body: Text('workout list')),
          ),
        ),
      );
      navigation.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => ValueListenableBuilder<bool>(
            valueListenable: visible,
            builder: (_, editing, _) => editing
                ? EachWorkoutSearch(rindex: 0)
                : const Scaffold(body: Text('replacement editor')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back_ios_outlined));
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(TextButton, '편집 취소 하기');
      expect(confirm, findsOneWidget);
      if (action == _Action.confirmAfterRemoval) {
        visible.value = false;
        await tester.pumpAndSettle();
        expect(find.byType(EachWorkoutSearch), findsNothing);
      }
      if (action == _Action.dismiss) {
        await tester.tapAt(const Offset(5, 5));
      } else {
        await tester.tap(confirm);
      }
      await tester.pumpAndSettle();
      expect(confirm, findsNothing);
      expect(workouts.restored, action == _Action.confirm ? [0] : isEmpty);
      expect(search.filterUpdates, action == _Action.confirm ? 1 : 0);
      switch (action) {
        case _Action.confirm:
          expect(find.text('workout list'), findsOneWidget);
        case _Action.dismiss:
          expect(find.byType(EachWorkoutSearch), findsOneWidget);
        case _Action.confirmAfterRemoval:
          expect(find.text('replacement editor'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
