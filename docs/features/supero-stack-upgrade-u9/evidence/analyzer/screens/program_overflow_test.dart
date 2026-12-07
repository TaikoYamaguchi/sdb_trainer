import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/search/download_program.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/famous.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/src/model/exercisesdata.dart' as exercise;
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';
import 'fixtures/synthetic_profile.dart';

class _Exercises extends ExercisesdataProvider {
  @override
  final exercisesdata = exercise.Exercisesdata(user_email: email, exercises: []);
}

class _ScreenScaler extends TextScaler {
  const _ScreenScaler();
  @override
  double get textScaleFactor => 0.6;
  @override
  double scale(double fontSize) => fontSize < 20 ? fontSize * 1.25 : fontSize;
}

void main() {
  for (final words in [60, 240]) {
    testWidgets('program description overflow at $words words', (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final description = List.filled(words, 'word').join(' ');
      final program = Famous(id: 1, type: 1, user_email: email, image: '',
        routinedata: Routinedatas(name: 'Program', mode: 1, exercises: [
          Program(progress: 0, plans: [Plans(exercises: [])]),
        ], routine_time: description),
        date: null, like: [], dislike: [], level: 1, subscribe: 0, category: []);
      await tester.pumpWidget(MultiProvider(providers: [
        ChangeNotifierProvider(create: (_) => FamousdataProvider()..downloadset(program)),
        ChangeNotifierProvider(create: (_) => WorkoutdataProvider()),
        ChangeNotifierProvider(create: (_) => PopProvider()),
        ChangeNotifierProvider(create: (_) => UserdataProvider()..setUserdata(User.fromJson(userJson))),
        ChangeNotifierProvider<ExercisesdataProvider>(create: (_) => _Exercises()),
      ], child: MaterialApp(home: MediaQuery(
          data: const MediaQueryData(size: Size(900, 1800), textScaler: _ScreenScaler()),
          child: DefaultTextStyle(style: const TextStyle(fontSize: 14), child: ProgramDownload(program: program))))));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(ProgramDownload));
      bool exceeds(TextScaler scaler) {
        final painter = TextPainter(text: TextSpan(text: description, style: DefaultTextStyle.of(context).style),
          textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 5)
          ..layout(maxWidth: MediaQuery.sizeOf(context).width);
        final result = painter.didExceedMaxLines;
        painter.dispose();
        return result;
      }
      final overflows = exceeds(TextScaler.linear(0.6));
      expect(overflows, words == 240);
      if (!overflows) expect(exceeds(const _ScreenScaler()), isTrue);
      expect(find.text('더 보기'), overflows ? findsOneWidget : findsNothing);
      expect(tester.widget<Text>(find.text(description)).maxLines, 5);
      if (overflows) {
        await tester.tap(find.text('더 보기'));
        await tester.pumpAndSettle();
        expect(find.text('접기'), findsOneWidget);
        expect(tester.widget<Text>(find.text(description)).maxLines, isNull);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
