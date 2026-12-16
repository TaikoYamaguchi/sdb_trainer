import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:sdb_trainer/pages/feed/photo_editer.dart';
import 'package:sdb_trainer/pages/search/download_program.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';
import 'package:sdb_trainer/src/utils/alerts.dart';
import 'callers.dart' as callers;

void main() {
  testWidgets('concrete factories, inferred members and keyed lifecycle', (tester) async {
    final key = GlobalKey();
    final page = KeepAlivePage(key: key, child: const SizedBox(width: 20));
    final make = page.createState;
    final first = make();
    final second = page.createState();
    expect(first.wantKeepAlive, isTrue);
    expect(second.wantKeepAlive, isTrue);
    expect(first.runtimeType, second.runtimeType);
    expect(first.runtimeType.toString(), '_KeepAlivePageState');
    expect(first, isNot(same(second)));
    expect(first.mounted, isFalse);
    expect(callers.factory10(page)().runtimeType, first.runtimeType);
    final download = ProgramDownload(program: Famous(
      id: 1, type: 1, user_email: 'test@example.invalid', image: '',
      routinedata: Routinedatas(name: 'test', mode: 1, exercises: [], routine_time: ''),
      date: null, like: [], dislike: [], level: 1, subscribe: 0, category: [],
    ));
    final downloadFactory = download.createState;
    expect(downloadFactory().item_map[1], '초급');
    expect(download.createState().ref_exercise, isEmpty);
    final alert = showsimpleAlerts(layer: 1, rindex: 0, eindex: 0);
    final alertState = alert.createState();
    alertState.title = 'custom';
    expect(alert.createState().title, isEmpty);
    expect(alertState.title, 'custom');
    await tester.pumpWidget(page);
    final mounted = key.currentState!;
    expect(mounted.runtimeType, first.runtimeType);
    expect(mounted.widget, same(page));
    final updated = KeepAlivePage(key: key, child: const SizedBox(width: 30));
    await tester.pumpWidget(updated);
    expect(key.currentState, same(mounted));
    expect(mounted.widget, same(updated));
    expect(find.byWidget(updated.child), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(mounted.mounted, isFalse);
    expect(key.currentState, isNull);
  });
}
