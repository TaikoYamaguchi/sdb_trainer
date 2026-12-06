import 'package:expandable/expandable.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/mystat/calendar_card.dart';
import 'package:sdb_trainer/pages/statistics/statics.dart';
import 'package:sdb_trainer/providers/chartIndexState.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/staticPageState.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/exercisesdata.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/widgets/program_panel_header.dart';

import 'fixtures/synthetic_profile.dart';

class _History extends HistorydataProvider {
  @override
  final historydata = SDBdataList(sdbdatas: []);
}

class _Exercises extends ExercisesdataProvider {
  @override
  final exercisesdata = Exercisesdata(user_email: email, exercises: []);
}

void main() {
  for (final dark in [false, true]) {
    for (final statistics in [false, true]) {
      testWidgets(
        'calendar month and buttons in statistics=$statistics, dark=$dark',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(960, 1500);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          KeyboardVisibilityTesting.setVisibilityForTesting(false);
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => ChartIndexProvider()),
                ChangeNotifierProvider(create: (_) => StaticPageProvider()),
                ChangeNotifierProvider<HistorydataProvider>(
                  create: (_) => _History(),
                ),
                ChangeNotifierProvider<ExercisesdataProvider>(
                  create: (_) => _Exercises(),
                ),
                ChangeNotifierProvider(
                  create: (_) =>
                      UserdataProvider()..setUserdata(User.fromJson(userJson)),
                ),
              ],
              child: MaterialApp(
                theme: dark ? ThemeData.dark() : ThemeData.light(),
                home: statistics
                    ? const Calendar()
                    : const Scaffold(body: CalendarCard()),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final current = DateTime.now();
          final format = DateFormat.yMMMM('ko_KR');
          expect(find.text(format.format(current)), findsOneWidget);
          await tester.tap(find.bySemanticsLabel('다음 달'));
          await tester.pumpAndSettle();
          expect(
            find.text(format.format(DateTime(current.year, current.month + 1))),
            findsOneWidget,
          );
          await tester.tap(find.bySemanticsLabel('이전 달'));
          await tester.pumpAndSettle();
          expect(find.text(format.format(current)), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
    testWidgets(
      'program header ink, arrow and nested exercise action in dark=$dark',
      (tester) async {
        final controller = ExpandableController();
        addTearDown(controller.dispose);
        var childTaps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? ThemeData.dark() : ThemeData.light(),
            home: Scaffold(
              body: ExpandablePanel(
                controller: controller,
                theme: const ExpandableThemeData(
                  hasIcon: false,
                  tapHeaderToExpand: false,
                ),
                header: ProgramPanelHeader(
                  controller: controller,
                  child: GestureDetector(
                    onTap: () => childTaps++,
                    child: const Text('운동 정보'),
                  ),
                ),
                collapsed: const Text('닫힘'),
                expanded: const Text('열림'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('운동 정보'));
        expect(childTaps, 1);
        expect(controller.expanded, isFalse);
        await tester.tap(find.byIcon(Icons.expand_more));
        await tester.pumpAndSettle();
        expect(controller.expanded, isTrue);
        expect(
          tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
          -.5,
        );
        await tester.tap(find.byIcon(Icons.expand_more));
        await tester.pumpAndSettle();
        expect(controller.expanded, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
