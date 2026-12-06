import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TransformationController transform;
  late List<int> selected;
  final chart = find.byType(LineChart);
  Future<void> mount(WidgetTester tester) async {
    transform = TransformationController();
    addTearDown(transform.dispose);
    selected = [];
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
      child: SizedBox(width: 400, height: 250, child: LineChart(
        LineChartData(
          minX: 0, maxX: 2, minY: 0, maxY: 10,
          titlesData: const FlTitlesData(show: false),
          lineTouchData: LineTouchData(touchCallback: (event, response) {
            final hit = response?.lineBarSpots;
            if (hit != null && hit.isNotEmpty) selected.add(hit.first.spotIndex);
          }),
          lineBarsData: [
            LineChartBarData(spots: const [FlSpot(0, 6), FlSpot(1, 6), FlSpot(2, 6)]),
            LineChartBarData(spots: const [FlSpot(0, 4), FlSpot(1, 5), FlSpot(2, 8)]),
          ],
        ),
        transformationConfig: FlTransformationConfig(
          scaleAxis: FlScaleAxis.free, transformationController: transform,
        ),
      )),
    ))));
    await tester.pumpAndSettle();
  }

  testWidgets('touch reports middle exercise index', (tester) async {
    await mount(tester);
    await tester.tapAt(tester.getCenter(chart));
    await tester.pumpAndSettle();
    expect(selected, contains(1));
  });

  testWidgets('pinch changes the visible range', (tester) async {
    await mount(tester);
    final p = tester.getCenter(chart);
    final left = await tester.startGesture(p - const Offset(30, 0), pointer: 3);
    final right = await tester.startGesture(p + const Offset(30, 0), pointer: 4);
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

  testWidgets('double tap zooms as requested by the existing screens', (tester) async {
    await mount(tester);
    await tester.tap(chart);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(chart);
    await tester.pumpAndSettle();
    expect(transform.value.getMaxScaleOnAxis(), greaterThan(1));
  });

  testWidgets('long press and drag zooms into a selection rectangle', (tester) async {
    await mount(tester);
    final p = tester.getCenter(chart);
    final drag = await tester.startGesture(p - const Offset(70, 40));
    await tester.pump(const Duration(milliseconds: 650));
    await drag.moveTo(p + const Offset(80, 45));
    await tester.pump(const Duration(milliseconds: 50));
    await drag.up();
    await tester.pumpAndSettle();
    expect(transform.value.getMaxScaleOnAxis(), greaterThan(1));
  });
}
