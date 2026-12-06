import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/mystat/weight_card.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:sdb_trainer/src/widgets/history_chart.dart';

void main() {
  testWidgets(
    'weight card keeps actual data with a missing goal and releases its keyboard listener',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(480, 980);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      KeyboardVisibilityTesting.setVisibilityForTesting(false);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final user = UserdataProvider()
        ..setUserdata(
          User(
            id: 1,
            email: 'weight@example.invalid',
            username: 'weight',
            nickname: 'weight',
            height: 170,
            weight: 69,
            height_unit: 'cm',
            weight_unit: 'kg',
            is_active: true,
            is_superuser: false,
            isMan: false,
            level: 1,
            point: 0,
            history_cnt: 0,
            created_at: '2026-01-01',
            image: '',
            like: [],
            liked: [],
            dislike: [],
            disliked: [],
            selfIntroduce: '',
            favor_exercise: [],
            bodyStats: [
              BodyStat(
                height: 170,
                height_goal: 170,
                date: '2026-01-01T10:00:00',
                weight: 70,
                weight_goal: 68,
              ),
              BodyStat(
                height: 170,
                height_goal: 170,
                date: '2026-01-04T10:00:00',
                weight: 69,
                weight_goal: null,
              ),
            ],
          ),
        );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: user,
          child: MaterialApp(
            theme: ThemeData(
              textTheme: Typography.material2021().englishLike.apply(
                fontFamily: 'Noto_Sans_KR',
                fontSizeFactor: 0.8,
              ),
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(focusNode: focus),
                    WeightCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HistoryChart), findsOneWidget);
      final chart = tester.widget<HistoryChart>(find.byType(HistoryChart));
      expect(chart.rows.map((r) => r.actual), [70, 69]);
      expect(chart.rows.last.goal, isNull);
      expect(
        tester
            .widget<LineChart>(find.byType(LineChart))
            .data
            .lineBarsData
            .last
            .spots
            .map((s) => s.y),
        [70, 69],
      );
      focus.requestFocus();
      KeyboardVisibilityTesting.setVisibilityForTesting(true);
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(tester.view.viewInsets.bottom, 0);
      KeyboardVisibilityTesting.setVisibilityForTesting(false);
      await tester.pump();
      expect(focus.hasFocus, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      KeyboardVisibilityTesting.setVisibilityForTesting(true);
      KeyboardVisibilityTesting.setVisibilityForTesting(false);
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
