import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/mystat/weight_card.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/model/userdata.dart';

class RecordingUser extends UserdataProvider {
  final writes = <(double, double)>[];
  @override
  dynamic setUserWeightAdd(dynamic date, dynamic weight, dynamic goal) {
    writes.add((weight as double, goal as double));
  }
}

void main() {
  for (final missing in [false, true]) {
    testWidgets('weight card submission with missing prior weight = $missing', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(480, 980);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      KeyboardVisibilityTesting.setVisibilityForTesting(false);
      final user = RecordingUser()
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
        ChangeNotifierProvider<UserdataProvider>.value(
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
                child: Column(children: [WeightCard()]),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final add = find
          .ancestor(
            of: find.byIcon(Icons.add).first,
            matching: find.byType(GestureDetector),
          )
          .first;
      Object? caught;
      runZonedGuarded(tester.widget<GestureDetector>(add).onTap!, (
        error,
        stack,
      ) {
        caught = error;
        user.userdata.bodyStats.last.weight = 69.0;
      });
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), '68.5');
      await tester.enterText(find.byType(TextField).at(1), '66.5');
      if (missing) user.userdata.bodyStats.last.weight = null;
      await tester.tap(find.widgetWithText(TextButton, '오늘 몸무게 기록하기'));
      await tester.pumpAndSettle();
      if (missing) {
        expect(caught, isA<TypeError>());
        expect(user.writes, isEmpty);
      } else {
        expect(caught, isNull);
        expect(user.writes, [(68.5, 66.5)]);
      }
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
