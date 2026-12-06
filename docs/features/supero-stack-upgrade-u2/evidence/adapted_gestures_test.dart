import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Standalone experiment on gesture composition. The cap is a fixture value.
// It is not a conversion of the legacy chart's maximumZoomLevel.
class GestureProbe extends StatefulWidget {
  const GestureProbe(this.transform, this.select, {super.key});
  final TransformationController transform;
  final ValueChanged<int> select;

  @override
  State<GestureProbe> createState() => _GestureProbeState();
}

class _GestureProbeState extends State<GestureProbe> {
  static const limit = 2.5;
  Offset? origin;
  Rect? selection;

  void zoom(Offset focus, double factor, Size canvas, Offset destination) {
    final previous = widget.transform.value.getMaxScaleOnAxis();
    final scale = (previous * factor).clamp(1.0, limit);
    final point = widget.transform.toScene(focus);
    final dx = (destination.dx - point.dx * scale).clamp(
      canvas.width * (1 - scale),
      0.0,
    );
    final dy = (destination.dy - point.dy * scale).clamp(
      canvas.height * (1 - scale),
      0.0,
    );
    widget.transform.value = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setEntry(0, 3, dx)
      ..setEntry(1, 3, dy);
  }

  void touch(FlTouchEvent event, LineTouchResponse? response, Size canvas) {
    if (event is FlLongPressStart) {
      origin = event.localPosition;
    } else if (event is FlLongPressMoveUpdate && origin != null) {
      setState(
        () => selection = Rect.fromPoints(
          origin!,
          event.localPosition,
        ).intersect(Offset.zero & canvas),
      );
    } else if (event is FlLongPressEnd) {
      final rect = selection;
      if (rect != null && rect.width > 8 && rect.height > 8) {
        zoom(
          rect.center,
          math.min(canvas.width / rect.width, canvas.height / rect.height),
          canvas,
          canvas.center(Offset.zero),
        );
      }
      setState(() {
        origin = null;
        selection = null;
      });
    } else if (event is FlTapUpEvent) {
      final spots = response?.lineBarSpots;
      if (spots != null && spots.isNotEmpty)
        widget.select(spots.first.spotIndex);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final canvas = bounds.biggest;
      Offset focal = Offset.zero;
      return GestureDetector(
        onDoubleTapDown: (e) => focal = e.localPosition,
        onDoubleTap: () => zoom(focal, 1.5, canvas, focal),
        child: Stack(
          fit: StackFit.expand,
          children: [
            LineChart(
              LineChartData(
                titlesData: const FlTitlesData(show: false),
                minX: 0,
                maxX: 2,
                minY: 0,
                maxY: 10,
                lineTouchData: LineTouchData(
                  touchCallback: (e, r) => touch(e, r, canvas),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [FlSpot(0, 6), FlSpot(1, 6), FlSpot(2, 6)],
                  ),
                  LineChartBarData(
                    spots: const [FlSpot(0, 4), FlSpot(1, 5), FlSpot(2, 8)],
                  ),
                ],
              ),
              transformationConfig: FlTransformationConfig(
                scaleAxis: FlScaleAxis.free,
                maxScale: limit,
                transformationController: widget.transform,
              ),
            ),
            if (selection != null)
              Positioned.fromRect(
                rect: selection!,
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: const Key('selection'),
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(90),
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

void main() {
  late TransformationController transform;
  late List<int> selected;
  final chart = find.byType(LineChart);
  Future<void> mount(WidgetTester tester) async {
    transform = TransformationController();
    addTearDown(transform.dispose);
    selected = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 250,
              child: GestureProbe(transform, selected.add),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('touch reports middle exercise index', (tester) async {
    await mount(tester);
    await tester.tapAt(tester.getCenter(chart));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 350));
    expect(selected, contains(1));
  });

  testWidgets('pinch changes the visible range', (tester) async {
    await mount(tester);
    final p = tester.getCenter(chart);
    final left = await tester.startGesture(p - const Offset(30, 0), pointer: 3);
    final right = await tester.startGesture(
      p + const Offset(30, 0),
      pointer: 4,
    );
    for (final delta in [45.0, 60.0, 85.0]) {
      await left.moveTo(p - Offset(delta, 0));
      await right.moveTo(p + Offset(delta, 0));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await right.up();
    await left.up();
    await tester.pumpAndSettle();
    expect(transform.value.getMaxScaleOnAxis(), greaterThan(1));
  });

  testWidgets('double tap zooms as requested by the existing screens', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(chart);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(chart);
    await tester.pumpAndSettle();
    expect(transform.value.getMaxScaleOnAxis(), greaterThan(1));
  });

  testWidgets(
    'pan moves the zoomed viewport and navigation disposes the gesture target',
    (tester) async {
      await mount(tester);
      await tester.tap(chart);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(chart);
      await tester.pumpAndSettle();
      final before = transform.value.getTranslation();
      await tester.dragFrom(tester.getCenter(chart), const Offset(35, 18));
      await tester.pumpAndSettle();
      final after = transform.value.getTranslation();
      expect(after.x, greaterThan(before.x));
      expect(after.y, greaterThan(before.y));
      final events = selected.length;
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.tapAt(const Offset(400, 300));
      await tester.pumpAndSettle();
      expect(selected, hasLength(events));
    },
  );

  testWidgets('long press and drag zooms into a selection rectangle', (
    tester,
  ) async {
    await mount(tester);
    final p = tester.getCenter(chart);
    final drag = await tester.startGesture(p - const Offset(70, 40));
    await tester.pump(const Duration(milliseconds: 650));
    await drag.moveTo(p + const Offset(80, 45));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('selection')), findsOneWidget);
    final rect = tester.getRect(find.byKey(const Key('selection')));
    expect(rect.width, closeTo(150, 1));
    expect(rect.height, closeTo(85, 1));
    await drag.up();
    await tester.pumpAndSettle();
    expect(transform.value.getMaxScaleOnAxis(), greaterThan(1));
    expect(transform.value.getMaxScaleOnAxis(), lessThanOrEqualTo(2.5));
    expect(find.byKey(const Key('selection')), findsNothing);
    // Selection center is 5 px right and 2.5 px below sample #1. At the
    // fixture scale cap of 2.5 the point moves left 12.5 and up 6.25 px.
    expect(transform.value.getMaxScaleOnAxis(), closeTo(2.5, 0.001));
    await tester.tapAt(p - const Offset(12.5, 6.25));
    await tester.pump(const Duration(milliseconds: 350));
    expect(selected, contains(1));
  });
}
