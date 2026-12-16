import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdb_trainer/src/utils/indicator.dart';
import 'package:sdb_trainer/src/utils/alerts.dart';
import 'package:sdb_trainer/src/utils/my_flexible_space_bar.dart' as bar;

bar.myFlexibleSpaceBar title() => const bar.myFlexibleSpaceBar(
  key: ValueKey('discarded'), title: Text('probe'), titlePadding: EdgeInsets.zero,
  titlePaddingTween: null,
);

Widget screen(double opacity) => MaterialApp(
  home: bar.myFlexibleSpaceBar.createSettings(
    toolbarOpacity: opacity, minExtent: 52, maxExtent: 120, currentExtent: 90,
    child: title(),
  ),
);

void main() {
  testWidgets('title style rounds alpha, keeps its element and clears at zero', (tester) async {
    State? mounted;
    for (final opacity in [0.0, 0.0001, 0.1, 0.5, 0.501, 0.999, 1.0, 0.0]) {
      await tester.pumpWidget(screen(opacity));
      final state = tester.state(find.byType(bar.myFlexibleSpaceBar));
      mounted ??= state;
      expect(state, same(mounted));
      expect(state.widget.key, isNull);
      final text = find.text('probe');
      expect(text, opacity > 0 ? findsOneWidget : findsNothing);
      if (opacity > 0) {
        final context = tester.element(text);
        final original = Theme.of(context).primaryTextTheme.titleLarge!.color!;
        final color = DefaultTextStyle.of(context).style.color!;
        expect(color, original.withOpacity(opacity));
        expect(color.toARGB32() >> 24, (255 * opacity).round());
      }
    }
    await tester.pumpWidget(const SizedBox());
    expect(mounted!.mounted, isFalse);
  });

  for (final opacity in [1.01, double.infinity]) {
    testWidgets('out of range title opacity $opacity fails in color path', (tester) async {
      final built = screen(opacity);
      final previous = FlutterError.onError;
      String? stack;
      FlutterError.onError = (details) {
        stack = details.stack.toString();
        previous!(details);
      };
      try {
        await tester.pumpWidget(built);
      } finally {
        FlutterError.onError = previous;
      }
      final error = tester.takeException();
      expect(error, isA<AssertionError>());
      print(stack?.split('\n').take(6).join('\n'));
      expect(stack, contains('my_flexible_space_bar.dart'));
      expect(error.toString(), anyOf(contains('dart:ui/painting.dart'), contains('opacity >= 0.0 && opacity <= 1.0')));
      print(error);
    });
  }

  test('settings reject negative and NaN before title build in debug', () {
    for (final opacity in [-1.0, double.negativeInfinity, double.nan]) {
      expect(() => screen(opacity), throwsA(isA<AssertionError>()
          .having((e) => e.toString(), 'settings', contains('toolbarOpacity >= 0.0'))));
    }
    expect(double.nan > 0.0, isFalse);
  });

  test('discarded keys and alert state allocation', () {
    expect(const Indicator(key: 'ignored', color: Colors.red, text: 't', isSquare: true).key, isNull);
    expect(title().key, isNull);
    final factories = <StatefulWidget>[
      showsimpleAlerts(layer: 0, rindex: 0, eindex: 0),
      newOnermAlerts(onerm: 1, sets: null, exercise: null),
      setWeightAlert(rindex: 0, pindex: 0, eindex: 0), title(),
    ];
    for (final widget in factories) {
      final first = widget.createState();
      final next = widget.createState();
      expect(first.runtimeType, next.runtimeType);
      expect(first, isNot(same(next)));
      expect(first.mounted, isFalse);
      print(first.runtimeType);
    }
  });

  testWidgets('removing or replacing a Container changes element ancestry', (tester) async {
    for (final width in <double?>[null, 120, 20]) {
      const child = SizedBox(key: ValueKey('inner'), width: 12, height: 15);
      final wrapped = Container(width: width, child: child);
      final other = width == null ? child : SizedBox(width: width, child: child);
      await tester.pumpWidget(Center(child: wrapped));
      final target = find.byKey(child.key!);
      final before = tester.element(target);
      final rect = tester.getRect(target);
      expect(find.ancestor(of: target, matching: find.byType(Container)), findsOneWidget);
      await tester.pumpWidget(Center(child: other));
      expect(tester.getRect(target), rect);
      expect(tester.element(target), isNot(same(before)));
      expect(find.ancestor(of: target, matching: find.byType(Container)), findsNothing);
    }
  });

  test('tab indicators and navigation background are distinct color slots', () {
    for (final base in [ThemeData.light(), ThemeData.dark()]) {
      const custom = Color(0xffb14d3b);
      final legacy = base.copyWith(indicatorColor: custom);
      final moved = base.copyWith(tabBarTheme: const TabBarThemeData(indicatorColor: custom));
      expect(legacy.indicatorColor, custom);
      expect(legacy.tabBarTheme.indicatorColor, isNull);
      expect(moved.tabBarTheme.indicatorColor, custom);
      expect(moved.indicatorColor, isNot(custom));
      expect(ThemeData.lerp(legacy, base, .5).indicatorColor,
          Color.lerp(custom, base.indicatorColor, .5));
    }
  });
}
