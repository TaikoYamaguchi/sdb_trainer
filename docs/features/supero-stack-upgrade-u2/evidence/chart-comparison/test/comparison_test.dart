import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supero_chart_comparison/chart_index.dart';
import 'package:supero_chart_comparison/composition.dart';

final reference = jsonDecode(File('test/inputs.json').readAsStringSync());
final trace = <String, Object?>{};
final chart = find.byType(LineChart);
final plot = find.byKey(const Key('history-plot'));
final shot = find.byKey(const Key('capture'));
LineChartData data(WidgetTester t) => t.widget<LineChart>(chart).data;
List<double> domain(LineChartData d) => [d.minX, d.maxX, d.minY, d.maxY];
Offset position(WidgetTester t, int index) {
  final d = data(t), p = d.lineBarsData.last.spots[index], r = t.getRect(plot);
  return Offset(
    r.left + r.width * (p.x - d.minX) / (d.maxX - d.minX),
    r.bottom - r.height * (p.y - d.minY) / (d.maxY - d.minY),
  );
}

List<Map<String, Object?>> ticks(WidgetTester t) => [
  for (final e
      in find
          .byWidgetPredicate(
            (w) => w is Text && w.key.toString().contains('date-tick-'),
          )
          .evaluate())
    {
      'text': (e.widget as Text).data,
      'tick': e.widget.key.toString(),
      'labelCenterX': t.getCenter(find.byWidget(e.widget)).dx,
    },
];
List<Exercises> exerciseRows(List rows) => [
  for (final (i, r) in rows.indexed)
    Exercises(
      name: 'Test',
      date: r[0],
      onerm: (r[1] as num).toDouble(),
      goal: (r[2] as num?)?.toDouble(),
      isCardio: false,
      sets: [Sets(index: 0, weight: 60 + i * 3, reps: 4 + i, ischecked: true)],
    ),
];
List<BodyStat> bodyRows(List rows) => [
  for (final r in rows)
    BodyStat.fromJson({
      'date': r[0],
      'weight': r[1],
      if (r[2] != null) 'weight_goal': r[2],
      'height': 170,
      'height_goal': 170,
    }),
];
Future<void> capture(WidgetTester t, String path) async {
  await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(shot);
    final img = await boundary.toImage(pixelRatio: 1);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('traces').createSync(recursive: true);
    File('traces/$path.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    img.dispose();
  });
}

class Mount {
  Mount(this.placement, this.rows, {this.dark = false, this.korean = true});
  final String placement;
  final bool dark, korean;
  final List rows;
  final provider = ChartIndexProvider();
  late final updates = ValueNotifier<List<Exercises>>(
    exerciseRows(placement == 'exercise' ? rows : []),
  );
  final navigator = GlobalKey<NavigatorState>();
  Future<void> start(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(480, 930);
    addTearDown(t.view.reset);
    final user = UserdataProvider((
      weight_unit: 'kg',
      bodyStats: bodyRows(placement == 'exercise' ? [] : rows),
    ));
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: user),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('ko'), Locale('en')],
          locale: korean ? const Locale('ko') : const Locale('en'),
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
            textTheme: Typography.material2021().englishLike.apply(
              fontSizeFactor: 0.8,
              fontFamily: 'Noto_Sans_KR',
              bodyColor: dark ? Colors.white : Colors.black,
              displayColor: dark ? Colors.white : Colors.black,
            ),
            scaffoldBackgroundColor: dark ? Colors.black : Colors.white,
            canvasColor: dark ? const Color(0xff101012) : Colors.white,
            hintColor: dark
                ? Colors.black45.withOpacity(.3)
                : Colors.white.withOpacity(.5),
            primaryColor: const Color(0xff7a28cb),
            primaryColorLight: dark ? Colors.white : Colors.black,
            primaryColorDark: dark
                ? const Color(0xff717171)
                : const Color(0xffb5b9c2),
            highlightColor: Colors.white,
            cardColor: Color(dark ? 0xff25272c : 0xfff2f3f5),
            fontFamily: 'Noto_Sans_KR',
          ),
          builder: (context, child) => RepaintBoundary(
            key: const Key('capture'),
            child: ColoredBox(
              color: Theme.of(context).canvasColor,
              child: child!,
            ),
          ),
          home: const Scaffold(body: Text('start')),
        ),
      ),
    );
    await t.pumpAndSettle();
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => ValueListenableBuilder<List<Exercises>>(
          valueListenable: updates,
          builder: (context, ex, child) => FixtureScreen(placement, ex),
        ),
      ),
    );
    await t.pumpAndSettle();
    if (placement == 'weight' || placement == 'statistics') {
      await t.drag(find.byType(PageView).first, const Offset(-420, 0));
      await t.pumpAndSettle();
    } else if (placement == 'compact') {
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    }
    expect(chart, findsOneWidget);
  }
}

Future<void> doubleTap(WidgetTester t, Offset p) async {
  await t.tapAt(p);
  await t.pump(const Duration(milliseconds: 70));
  await t.tapAt(p);
  await t.pumpAndSettle();
  await t.pump(const Duration(milliseconds: 350));
}

Future<void> pinch(WidgetTester t, Offset p) async {
  final a = await t.startGesture(p - const Offset(15, 12)),
      b = await t.startGesture(p + const Offset(15, 12));
  for (final i in [2.0, 3.0, 4.0]) {
    await a.moveTo(p - Offset(15 * i, 12 * i));
    await b.moveTo(p + Offset(15 * i, 12 * i));
    await t.pump(const Duration(milliseconds: 30));
  }
  await b.up();
  await a.up();
  await t.pumpAndSettle();
}

Future<void> rectangle(
  WidgetTester t,
  Offset p,
  bool exercise, {
  String? file,
}) async {
  final a = await t.startGesture(p - const Offset(36, 23));
  await t.pump(const Duration(milliseconds: 610));
  await a.moveTo(p + const Offset(36, 23));
  await t.pump();
  final target = find.byKey(const Key('selection'));
  final decoration = t.widget<DecoratedBox>(target).decoration as BoxDecoration;
  expect(decoration.color, exercise ? Colors.white : Colors.grey);
  final border = decoration.border! as Border;
  expect(border.top.width, 2);
  expect(border.top.color, Colors.red);
  expect(t.getSize(target), const Size(72, 46));
  if (file != null) await capture(t, file);
  await a.up();
  await t.pumpAndSettle();
  expect(target, findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('Noto_Sans_KR')
      ..addFont(rootBundle.load('fonts/NotoSansKR-Regular.otf'));
    await font.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  tearDownAll(() {
    Directory('traces').createSync(recursive: true);
    File('traces/observations.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(trace)}\n',
    );
  });
  for (final c in [
    (['2021-01-01', '2027-01-01'], true),
    (['2026-01-01T10:05:00', '2026-01-01T10:26:00'], false),
  ]) {
    testWidgets('adaptive distinct labels for ${c.$1}', (t) async {
      final m = Mount('exercise', [
        [c.$1.first, 75, 80],
        [c.$1.last, 77, 82],
      ]);
      await m.start(t);
      final labels = ticks(t).map((e) => e['text'] as String).toList();
      expect(labels.length, greaterThan(1));
      expect(labels.toSet(), hasLength(labels.length));
      expect(
        labels.every(
          (s) => c.$2 ? s.contains(RegExp(r'20[12][0-9]')) : s.contains(':'),
        ),
        true,
      );
      await t.tapAt(position(t, 1));
      await t.pump(const Duration(milliseconds: 350));
      await t.pumpAndSettle();
      final text = t
          .widget<Text>(find.byKey(const Key('history-tooltip')))
          .data!;
      expect(text, contains(c.$2 ? '2027' : '10:26'));
      trace[c.$2 ? 'multi-year' : 'sub-hour'] = {
        'ticks': labels,
        'tooltip': text,
      };
    });
  }
  testWidgets(
    'body history spanning midnight and new year preserves minute and year',
    (t) async {
      await Mount('statistics', [
        ['2026-12-31T23:45:00', 75, 76],
        ['2027-01-01T00:15:00', 77, 78],
      ]).start(t);
      final labels = ticks(t).map((e) => e['text'] as String).toList();
      expect(labels.length, greaterThan(1));
      expect(labels.toSet(), hasLength(labels.length));
      expect(
        labels.every((s) => s.contains(':') && s.contains(RegExp(r'202[67]'))),
        true,
      );
      await t.tapAt(position(t, 1));
      await t.pump(const Duration(milliseconds: 350));
      await t.pumpAndSettle();
      expect(
        t.widget<Text>(find.byKey(const Key('history-tooltip'))).data,
        contains('00:15'),
      );
      trace['new-year-minutes'] = {'ticks': labels};
    },
  );
  for (final dark in [false, true]) {
    testWidgets(
      'selected tooltip is legible in ${dark ? 'dark' : 'light'} theme',
      (t) async {
        await Mount(
          'exercise',
          reference['fixtures'][5]['rows'],
          dark: dark,
        ).start(t);
        await t.tapAt(position(t, 2));
        await t.pump(const Duration(milliseconds: 350));
        await t.pumpAndSettle();
        final target = find.byKey(const Key('history-tooltip'));
        final fg = t.widget<Text>(target).style!.color!;
        final bg = t
            .widget<Material>(
              find.ancestor(of: target, matching: find.byType(Material)).first,
            )
            .color!;
        final luminance = [fg.computeLuminance(), bg.computeLuminance()]
          ..sort();
        final ratio = (luminance.last + .05) / (luminance.first + .05);
        expect(ratio, greaterThanOrEqualTo(4.5));
        trace['tooltip-${dark ? 'dark' : 'light'}'] = {
          'foreground': fg.toARGB32(),
          'background': bg.toARGB32(),
          'contrast': ratio,
        };
        await capture(t, 'exercise-${dark ? 'dark' : 'light'}-tooltip');
      },
    );
  }
  for (final placement in ['weight', 'statistics', 'compact', 'exercise']) {
    final ex = placement == 'exercise';
    final cases = (reference['fixtures'] as List)
        .where((v) => v['kind'] == (ex ? 'exercise' : 'body'))
        .toList();
    for (final dark in [false, true]) {
      final id = '$placement-${dark ? 'dark' : 'light'}';
      testWidgets(
        '$id chart, ticks, gradient, markers, legends and screen controls',
        (t) async {
          final rows = cases.last['rows'] as List;
          final m = Mount(placement, rows, dark: dark, korean: !dark);
          await m.start(t);
          final d = data(t),
              goal = d.lineBarsData.first,
              actual = d.lineBarsData.last;
          final expectedLegend = (cases.last['legend'] as List).cast<String>();
          expect(d.minY, cases.last['expected_y_min']);
          expect(
            actual.spots.map((e) => e.x).toList(),
            cases.last['elapsed_days'],
          );
          expect(actual.spots.map((e) => e.y), rows.map((r) => r[1]));
          expect(goal.spots.map((e) => e.y), rows.map((r) => r[2]));
          expect(
            goal.color,
            ex
                ? const Color(0xff101012)
                : dark
                ? Colors.white
                : Colors.black,
          );
          expect(actual.barWidth, 5);
          final grad = actual.gradient! as LinearGradient;
          const purple = Color(0xff7a28cb), pink = Color(0xfffc60a8);
          expect(grad.stops, [0, .4, .6, 1]);
          expect(grad.begin, Alignment.topRight);
          expect(grad.end, Alignment.bottomLeft);
          expect(grad.colors, [
            pink.withOpacity(.7),
            purple.withOpacity(.9),
            purple.withOpacity(.9),
            pink.withOpacity(.7),
          ]);
          final dot = actual.dotData.getDotPainter(
            actual.spots[1],
            0,
            actual,
            1,
          ) as FlDotCirclePainter;
          expect(dot.getSize(actual.spots[1]), const Size(6, 6));
          expect(dot.strokeColor, purple);
          expect(dot.color, purple);
          expect(dot.strokeWidth, 3);
          for (final label in expectedLegend)
            expect(
              t.getCenter(find.text(label)).dy,
              greaterThan(t.getBottomLeft(plot).dy),
            );
          final a = position(t, 1) - position(t, 0),
              b = position(t, 3) - position(t, 2);
          expect(b.dx / a.dx, closeTo(4, 1e-6));
          expect(position(t, 1).dx, position(t, 2).dx);
          final labels = ticks(t);
          expect(labels.length, greaterThan(1));
          expect(
            labels.first['text'].toString(),
            contains(dark ? 'Jan' : '1월'),
          );
          trace[id] = {
            'plot': t.getRect(plot).toString(),
            'domain': domain(d),
            'ticks': labels,
            'points': [
              for (var i = 0; i < rows.length; i++) position(t, i).toString(),
            ],
            'lineWidth': actual.barWidth,
            'goalColor': goal.color!.toARGB32(),
            'gradient': grad.colors.map((c) => c.toARGB32()).toList(),
            'markerSize': dot.getSize(actual.spots[1]).toString(),
            'markerBorder': dot.strokeWidth,
            'legendCenters': [
              for (final label in expectedLegend)
                t.getCenter(find.text(label)).toString(),
            ],
          };
          if (placement == 'weight' || placement == 'statistics') {
            for (final label in ['on', 'off']) {
              final paragraph = t.renderObject<RenderParagraph>(
                find.text(label),
              );
              final box = paragraph
                  .getBoxesForSelection(
                    TextSelection(baseOffset: 0, extentOffset: label.length),
                  )
                  .single
                  .toRect();
              expect(box.height, lessThanOrEqualTo(24));
              expect(box.width, lessThanOrEqualTo(46));
              expect(paragraph.text.style!.fontFamily, 'Noto_Sans_KR');
            }
          }
          await capture(t, id);
          for (final label in expectedLegend) {
            await t.tap(find.text(label));
            await t.pumpAndSettle();
            expect(data(t).lineBarsData.length, 1);
            expect(
              data(t).lineBarsData.single.spots[1].y,
              rows[1][label == expectedLegend.first ? 1 : 2],
            );
            await t.tap(find.text(label));
            await t.pumpAndSettle();
            expect(data(t).lineBarsData.length, 2);
          }
          if (placement == 'weight' || placement == 'statistics') {
            await t.tap(find.text('off'));
            await t.pumpAndSettle();
            expect(chart, findsNothing);
            await t.tap(find.text('on'));
            await t.pumpAndSettle();
            expect(chart, findsOneWidget);
          }
          if (placement == 'compact') {
            await t.tap(find.text('닫기'));
            await t.pumpAndSettle();
            expect(chart, findsNothing);
          }
        },
      );
    }
    for (final fixture in [
      ...cases.take(2),
      {
        'rows': [
          ['2026-01-01', 77, null],
        ],
        'expected_y_min': 77,
      },
    ]) {
      final rows = fixture['rows'] as List;
      testWidgets('$placement minimum and missing goal ${rows.toString()}', (
        t,
      ) async {
        await Mount(placement, rows).start(t);
        expect(data(t).minY, fixture['expected_y_min']);
        if (rows.isNotEmpty && rows.first[2] == null) {
          expect(data(t).lineBarsData.first.spots.single, FlSpot.nullSpot);
          if (ex) expect(find.text('1RM: 77.0/—kg'), findsOneWidget);
        }
      });
    }
    testWidgets('$placement canceled rectangle leaves viewport unchanged', (
      t,
    ) async {
      await Mount(placement, cases.last['rows']).start(t);
      final before = domain(data(t)), p = t.getCenter(plot);
      final drag = await t.startGesture(p - const Offset(28, 20));
      await t.pump(const Duration(milliseconds: 650));
      await drag.moveTo(p + const Offset(28, 20));
      await t.pump();
      expect(find.byKey(const Key('selection')), findsOneWidget);
      await drag.cancel();
      await t.pumpAndSettle();
      expect(find.byKey(const Key('selection')), findsNothing);
      expect(domain(data(t)), before);
    });
    if (ex)
      testWidgets(
        'replacement of only set content immediately clears pending selection and tooltip',
        (t) async {
          final m = Mount('exercise', cases.last['rows']);
          await m.start(t);
          await t.tapAt(position(t, 2));
          await t.pump(const Duration(milliseconds: 350));
          await t.pumpAndSettle();
          expect(m.provider.staticChartPointIndex, 2);
          expect(find.byKey(const Key('history-tooltip')), findsOneWidget);
          final updated = exerciseRows(cases.last['rows']);
          updated[2].sets[0].weight = 52;
          m.updates.value = updated;
          await t.pump();
          expect(find.textContaining('1RM: '), findsNWidgets(4));
          expect(find.byKey(const Key('history-tooltip')), findsNothing);
          await t.pumpAndSettle();
          expect(m.provider.staticChartPointIndex, -1);
          expect(find.text('52.0'), findsOneWidget);
        },
      );
    for (final gesture in ['pinch', 'double', 'rectangle']) {
      testWidgets(
        '$placement $gesture actual viewport, pan bounds and source hit',
        (t) async {
          final m = Mount(placement, cases.last['rows']);
          await m.start(t);
          final full = data(t), center = t.getCenter(plot);
          final samples = <Object?>[];
          for (var i = 0; i < 3; i++) {
            switch (gesture) {
              case 'pinch':
                await pinch(t, center);
              case 'double':
                await doubleTap(t, center);
              case 'rectangle':
                await rectangle(
                  t,
                  center,
                  ex,
                  file: i == 0 && placement == 'exercise'
                      ? 'exercise-selection'
                      : null,
                );
            }
            final d = data(t);
            final rx = (d.maxX - d.minX) / (full.maxX - full.minX),
                ry = (d.maxY - d.minY) / (full.maxY - full.minY);
            expect(rx, greaterThanOrEqualTo(.7 - 1e-8));
            expect(ry, greaterThanOrEqualTo(.7 - 1e-8));
            expect(rx, lessThan(1));
            expect(ry, lessThan(1));
            samples.add({
              'viewport': domain(d),
              'fractions': [rx, ry],
              'ticks': ticks(t),
            });
          }
          final d = data(t);
          expect(
            (d.maxX - d.minX) / (full.maxX - full.minX),
            closeTo(.7, 1e-8),
          );
          expect(
            (d.maxY - d.minY) / (full.maxY - full.minY),
            closeTo(.7, 1e-8),
          );
          final ends = <Object?>[];
          for (final delta in [
            const Offset(-300, -130),
            const Offset(300, 130),
          ]) {
            for (var i = 0; i < 3; i++) {
              await t.dragFrom(center, delta);
              await t.pumpAndSettle();
            }
            final end = data(t);
            expect(
              delta.dx < 0 ? end.maxX : end.minX,
              closeTo(delta.dx < 0 ? full.maxX : full.minX, 1e-6),
            );
            expect(
              delta.dy < 0 ? end.minY : end.maxY,
              closeTo(delta.dy < 0 ? full.minY : full.maxY, 1e-6),
            );
            ends.add(domain(end));
          }
          // x is at the left edge and the upper y-domain is visible. Exercise #2
          // shares its date with #1 and must win on vertical distance.
          final p = position(t, 2);
          expect(t.getRect(plot).inflate(.01).contains(p), isTrue);
          await t.tapAt(p);
          await t.pump(const Duration(milliseconds: 350));
          await t.pumpAndSettle();
          final tooltip = t
              .widget<Text>(find.byKey(const Key('history-tooltip')))
              .data!;
          expect(tooltip, contains(ex ? '1rm 110' : '몸무게 76'));
          if (ex) {
            expect(m.provider.staticChartPointIndex, 2);
            expect(find.text(cases.last['expected_detail']), findsOneWidget);
            expect(find.text('66.0'), findsOneWidget);
            expect(find.text('6'), findsOneWidget);
            expect(find.text('2026-01-03'), findsOneWidget);
            expect(find.text('1RM: 80.0/90.0kg'), findsNothing);
            await capture(t, 'exercise-$gesture-detail');
            m.updates.value = exerciseRows([
              ['2026-03-15', 65, 70],
              ['2026-03-16', 75, 90],
            ]);
            await t.pumpAndSettle();
            expect(m.provider.staticChartPointIndex, -1);
            expect(find.text('1RM: 65.0/70.0kg'), findsOneWidget);
            expect(find.text('1RM: 75.0/90.0kg'), findsOneWidget);
            m.updates.value = exerciseRows(cases.last['rows']);
            await t.pumpAndSettle();
            await t.tapAt(position(t, 2));
            await t.pump(const Duration(milliseconds: 350));
            await t.pumpAndSettle();
            expect(m.provider.staticChartPointIndex, 2);
            m.navigator.currentState!.pop();
            await t.pumpAndSettle();
            expect(m.provider.staticChartPointIndex, -1);
            m.navigator.currentState!.push(
              MaterialPageRoute<void>(
                builder: (c) => FixtureScreen('exercise', m.updates.value),
              ),
            );
            await t.pumpAndSettle();
            expect(
              find.textContaining('1RM: '),
              findsNWidgets(cases.last['after_reset_count']),
            );
          }
          trace['$placement-$gesture'] = {
            'fullDomain': domain(full),
            'interactions': samples,
            'panEnds': ends,
            'postZoomHitPixel': p.toString(),
            'tooltip': tooltip,
            'sourceIndex': ex ? 2 : null,
          };
        },
      );
    }
  }
}
