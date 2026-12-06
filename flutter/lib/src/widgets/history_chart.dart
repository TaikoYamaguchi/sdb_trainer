import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:intl/intl.dart';

typedef Sample = ({DateTime date, double actual, double? goal});

class HistoryChart extends StatefulWidget {
  const HistoryChart({
    super.key,
    required this.rows,
    required this.exercise,
    required this.gradient,
    this.onPoint,
  });
  final List<Sample> rows;
  final bool exercise;
  final Gradient gradient;
  final ValueChanged<int>? onPoint;

  @override
  State<HistoryChart> createState() => _HistoryChartState();
}

class _HistoryChartState extends State<HistoryChart> {
  // Normalized from the lower axis limits. y increases upwards.
  static const full = Rect.fromLTWH(0, 0, 1, 1);
  static const minFraction = 0.7;
  Rect view = full;
  Rect startView = full;
  Offset anchor = Offset.zero;
  Offset? rectStart;
  Rect? selection;
  bool showGoal = true;
  bool showActual = true;
  (int, bool)? selected;

  @override
  void didUpdateWidget(HistoryChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rows.length != widget.rows.length ||
        oldWidget.rows.indexed.any((e) => e.$2 != widget.rows[e.$1])) {
      view = full;
      selected = null;
      rectStart = null;
      selection = null;
    }
  }

  Rect bounded(double x, double y, double w, double h) {
    final width = w.clamp(minFraction, 1.0);
    final height = h.clamp(minFraction, 1.0);
    return Rect.fromLTWH(
      x.clamp(0, 1 - width),
      y.clamp(0, 1 - height),
      width,
      height,
    );
  }

  Offset fraction(Offset p, Size s) =>
      Offset(p.dx / s.width, 1 - p.dy / s.height);

  void scale(Rect from, Offset origin, Offset focus, double factor) {
    final w = (from.width / factor).clamp(minFraction, 1.0);
    final h = (from.height / factor).clamp(minFraction, 1.0);
    setState(() {
      view = bounded(
        from.left + origin.dx * from.width - focus.dx * w,
        from.top + origin.dy * from.height - focus.dy * h,
        w,
        h,
      );
      selected = null;
    });
  }

  void finishRect(Size size) {
    final r = selection;
    setState(() {
      if (r != null && r.width >= 4 && r.height >= 4) {
        final center = fraction(r.center, size);
        final w = (view.width * r.width / size.width).clamp(minFraction, 1.0);
        final h = (view.height * r.height / size.height).clamp(
          minFraction,
          1.0,
        );
        view = bounded(
          view.left + center.dx * view.width - w / 2,
          view.top + center.dy * view.height - h / 2,
          w,
          h,
        );
        selected = null;
      }
      selection = null;
      rectStart = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final rows = widget.rows;
    final base = rows.isEmpty
        ? DateTime.utc(2000)
        : rows.map((r) => r.date).reduce((a, b) => a.isBefore(b) ? a : b);
    double day(DateTime date) =>
        date.difference(base).inMilliseconds / Duration.millisecondsPerDay;
    DateTime date(double d) => base.add(
      Duration(milliseconds: (d * Duration.millisecondsPerDay).round()),
    );
    final xs = [for (final r in rows) day(r.date)];
    final topX = xs.isEmpty ? 0.0 : xs.reduce(math.max);
    final loX = topX == 0 ? -0.5 : -topX * 0.035;
    final hiX = topX == 0 ? 0.5 : topX * 1.035;
    final min = rows.isEmpty ? 0.0 : rows.map((r) => r.actual).reduce(math.min);
    final loY = widget.exercise && rows.length > 1 ? min * 0.9 : min;
    final peak = rows.fold<double>(
      loY,
      (p, r) => math.max(p, math.max(r.actual, r.goal ?? r.actual)),
    );
    final hiY = peak + math.max(1.0, (peak - loY) * 0.07);
    final x0 = loX + view.left * (hiX - loX),
        x1 = loX + view.right * (hiX - loX);
    final y0 = loY + view.top * (hiY - loY),
        y1 = loY + view.bottom * (hiY - loY);
    final goalName = widget.exercise ? 'goal' : '목표';
    final actualName = widget.exercise ? '1rm' : '몸무게';
    final goalColor = widget.exercise
        ? const Color(0xff101012)
        : theme.primaryColorLight;
    final actualBar = LineChartBarData(
      spots: [for (final (i, r) in rows.indexed) FlSpot(xs[i], r.actual)],
      barWidth: 5,
      gradient: widget.gradient,
      dotData: FlDotData(
        getDotPainter: (s, p, b, i) => FlDotCirclePainter(
          // fl_chart paints its stroke outside the radius; total diameter = 6.
          radius: 0,
          strokeWidth: 3,
          color: theme.primaryColor,
          strokeColor: theme.primaryColor,
        ),
      ),
    );
    final goalBar = LineChartBarData(
      spots: [
        for (final (i, r) in rows.indexed)
          if (r.goal case final double y) FlSpot(xs[i], y) else FlSpot.nullSpot,
      ],
      color: goalColor,
      barWidth: 2,
      dotData: const FlDotData(show: false),
    );
    Widget legend(String name, bool actual, bool shown, Color color) => InkWell(
      onTap: () => setState(() {
        if (actual) {
          showActual = !showActual;
        } else {
          showGoal = !showGoal;
        }
        selected = null;
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              child: Divider(
                color: shown ? color : theme.disabledColor,
                thickness: 2,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              name,
              style: TextStyle(
                color: shown ? theme.primaryColorLight : theme.disabledColor,
              ),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const left = 42.0, bottom = 24.0, edge = 10.0;
              final size = Size(
                math.max(1, box.maxWidth - left - edge),
                math.max(1, box.maxHeight - bottom - edge),
              );
              Offset pixel(int i, double value) => Offset(
                (xs[i] - x0) / (x1 - x0) * size.width,
                (y1 - value) / (y1 - y0) * size.height,
              );
              void hit(Offset tap) {
                (int, bool)? best;
                var distance = 18.0;
                for (final (i, r) in rows.indexed) {
                  for (final actual in [true, false]) {
                    final y = actual ? r.actual : r.goal;
                    if (y == null ||
                        (actual ? !showActual : !showGoal) ||
                        y < y0 ||
                        y > y1 ||
                        xs[i] < x0 ||
                        xs[i] > x1) {
                      continue;
                    }
                    final d = (pixel(i, y) - tap).distance;
                    if (d < distance) {
                      distance = d;
                      best = (i, actual);
                    }
                  }
                }
                setState(() => selected = best);
                if (best != null) widget.onPoint?.call(best.$1);
              }

              final desired =
                  (x1 - x0) / math.max(2, (size.width / 90).floor());
              const intervals = [
                1 / 86400,
                5 / 86400,
                15 / 86400,
                30 / 86400,
                1 / 1440,
                5 / 1440,
                15 / 1440,
                30 / 1440,
                1 / 24,
                1 / 12,
                0.25,
                0.5,
                1.0,
                2.0,
                3.0,
                5.0,
                7.0,
                14.0,
                30.0,
                90.0,
                365.0,
              ];
              final tick = intervals.firstWhere(
                (n) => n >= desired,
                orElse: () => 365.0 * (desired / 365).ceil(),
              );
              final crossYear =
                  date(x0.clamp(0.0, topX)).year !=
                  date(x1.clamp(0.0, topX)).year;
              final DateFormat formatter;
              if (tick >= 365) {
                formatter = DateFormat.y(locale);
              } else if (crossYear) {
                formatter = DateFormat.yMd(locale);
                if (tick < 1) {
                  if (tick < 1 / 1440) {
                    formatter.add_Hms();
                  } else {
                    formatter.add_Hm();
                  }
                }
              } else if (tick < 1 / 1440) {
                formatter = DateFormat.Hms(locale);
              } else if (tick < 1 && x1 - x0 <= 1) {
                formatter = DateFormat.Hm(locale);
              } else if (tick < 1) {
                formatter = DateFormat.Md(locale).add_Hm();
              } else {
                formatter = DateFormat.MMMd(locale);
              }
              // Align long intervals to civil years rather than accumulating
              // leap-day offsets in fixed blocks of 365 elapsed days.
              final tickDays = <double>[];
              if (tick >= 365) {
                final years = (tick / 365).round();
                for (var year = date(x0).year; year <= date(x1).year; year++) {
                  if (year % years != 0) continue;
                  final january = base.isUtc
                      ? DateTime.utc(year)
                      : DateTime(year);
                  final x = day(january);
                  if (x >= x0 && x <= x1) tickDays.add(x);
                }
              } else {
                for (var n = (x0 / tick).ceil(); n <= (x1 / tick).floor(); n++) {
                  tickDays.add(n * tick);
                }
              }
              final tooltipDate = crossYear
                  ? DateFormat.yMMMd(locale)
                  : DateFormat.MMMd(locale);
              if (tick < 1) {
                if (tick < 1 / 1440) {
                  tooltipDate.add_Hms();
                } else {
                  tooltipDate.add_Hm();
                }
              }
              final picked = selected;
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final x in tickDays)
                    Positioned(
                      left: (left + (x - x0) / (x1 - x0) * size.width - 44)
                          .clamp(0.0, math.max(0.0, box.maxWidth - 88)),
                      top: size.height + edge,
                      width: 88,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatter.format(date(x)),
                          key: ValueKey('date-tick-$x'),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.primaryColorLight,
                          ),
                        ),
                      ),
                    ),
                  for (var n = 0; n <= 4; n++)
                    Positioned(
                      left: 0,
                      width: left - 4,
                      top: (edge + size.height * (1 - n / 4) - 7).clamp(
                        0.0,
                        size.height + edge,
                      ),
                      child: Text(
                        NumberFormat(
                          '0.#',
                          locale,
                        ).format(y0 + (y1 - y0) * n / 4),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10,
                          color: theme.primaryColorLight,
                        ),
                      ),
                    ),
                  Positioned(
                    left: left,
                    top: edge,
                    width: size.width,
                    height: size.height,
                    child: GestureDetector(
                      key: const Key('history-plot'),
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (e) => hit(e.localPosition),
                      onDoubleTapDown: (e) =>
                          anchor = fraction(e.localPosition, size),
                      onDoubleTap: () => scale(view, anchor, anchor, 1.25),
                      onLongPressStart: (e) {
                        rectStart = e.localPosition;
                      },
                      onLongPressMoveUpdate: (e) {
                        if (rectStart != null) {
                          setState(
                            () => selection = Rect.fromPoints(
                              rectStart!,
                              e.localPosition,
                            ).intersect(Offset.zero & size),
                          );
                        }
                      },
                      onLongPressEnd: (e) => finishRect(size),
                      onLongPressCancel: () {
                        if (rectStart != null) {
                          setState(() {
                            rectStart = null;
                            selection = null;
                          });
                        }
                      },
                      child: Listener(
                        onPointerCancel: (_) {
                          if (rectStart != null) {
                            setState(() {
                              rectStart = null;
                              selection = null;
                            });
                          }
                        },
                        child: RawGestureDetector(
                          behavior: HitTestBehavior.opaque,
                          gestures: {
                            _PlotScale:
                                GestureRecognizerFactoryWithHandlers<
                                  _PlotScale
                                >(_PlotScale.new, (g) {
                                  g.zoomed = view != full;
                                  g.onStart = (e) {
                                    startView = view;
                                    anchor = fraction(e.localFocalPoint, size);
                                  };
                                  g.onUpdate = (e) => scale(
                                    startView,
                                    anchor,
                                    fraction(e.localFocalPoint, size),
                                    e.scale,
                                  );
                                }),
                          },
                          child: IgnorePointer(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                LineChart(
                                  LineChartData(
                                    minX: x0,
                                    maxX: x1,
                                    minY: y0,
                                    maxY: y1,
                                    clipData: const FlClipData.all(),
                                    borderData: FlBorderData(show: false),
                                    titlesData: const FlTitlesData(show: false),
                                    gridData: const FlGridData(show: false),
                                    lineTouchData: const LineTouchData(
                                      enabled: false,
                                    ),
                                    lineBarsData: [
                                      if (showGoal) goalBar,
                                      if (showActual) actualBar,
                                    ],
                                  ),
                                  duration: Duration.zero,
                                ),
                                if (selection != null)
                                  Positioned.fromRect(
                                    rect: selection!,
                                    child: DecoratedBox(
                                      key: const Key('selection'),
                                      decoration: BoxDecoration(
                                        color: widget.exercise
                                            ? Colors.white
                                            : Colors.grey,
                                        border: Border.all(
                                          color: Colors.red,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (picked != null)
                                  Builder(
                                    builder: (context) {
                                      final row = rows[picked.$1],
                                          value = picked.$2
                                              ? row.actual
                                              : row.goal!;
                                      final p = pixel(picked.$1, value);
                                      return Positioned(
                                        left: (p.dx - 60).clamp(
                                          0.0,
                                          math.max(0.0, size.width - 120),
                                        ),
                                        top: (p.dy - 36).clamp(
                                          0.0,
                                          math.max(0.0, size.height - 35),
                                        ),
                                        width: 120,
                                        child: Material(
                                          color: theme.cardColor,
                                          child: Text(
                                            '${tooltipDate.format(row.date)} · ${picked.$2 ? actualName : goalName} ${NumberFormat.decimalPattern(locale).format(value)}',
                                            key: const Key('history-tooltip'),
                                            style: TextStyle(
                                              color: theme.primaryColorLight,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            legend(goalName, false, showGoal, goalColor),
            legend(actualName, true, showActual, theme.primaryColor),
          ],
        ),
      ],
    );
  }
}

// A horizontally paged parent also recognizes drags. After zoom, a drag over
// the plot must pan both axes before the ancestor can take the pointer.
class _PlotScale extends ScaleGestureRecognizer {
  bool zoomed = false;
  final _down = <int, Offset>{};
  @override
  void addAllowedPointer(PointerDownEvent event) {
    _down[event.pointer] = event.position;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    final origin = _down[event.pointer];
    if (event is PointerMoveEvent &&
        origin != null &&
        (zoomed || _down.length > 1) &&
        (event.position - origin).distance > kTouchSlop) {
      resolve(GestureDisposition.accepted);
    }
    super.handleEvent(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _down.clear();
    super.didStopTrackingLastPointer(pointer);
  }

  @override
  void stopTrackingPointer(int pointer) {
    _down.remove(pointer);
    super.stopTrackingPointer(pointer);
  }
}
