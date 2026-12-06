import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_test/flutter_test.dart';

// Characterize the public builder/controller and proposed inset signal with synthetic events.
void main() {
  testWidgets('show, hide, focus and cancellation on route disposal', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    addTearDown(tester.view.resetViewInsets);
    KeyboardVisibilityTesting.setVisibilityForTesting(false);
    final transitions = <bool>[];
    final subscription = KeyboardVisibilityController().onChange.listen((visible) {
      transitions.add(visible);
      if (!visible) focus.unfocus();
    });
    await tester.pumpWidget(MaterialApp(home: Scaffold(resizeToAvoidBottomInset: false, body: KeyboardVisibilityBuilder(
      builder: (context, visible) => Column(children: [
        Text('native $visible, inset ${MediaQuery.viewInsetsOf(context).bottom > 0}'),
        TextField(focusNode: focus),
      ]),
    ))));
    expect(find.text('native false, inset false'), findsOneWidget);
    focus.requestFocus();
    KeyboardVisibilityTesting.setVisibilityForTesting(true);
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('native true, inset true'), findsOneWidget);
    expect(focus.hasFocus, isTrue);
    // A visible IME can report zero bottom occlusion. Preserve both observations.
    tester.view.resetViewInsets();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('native true, inset false'), findsOneWidget);
    KeyboardVisibilityTesting.setVisibilityForTesting(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('native false, inset false'), findsOneWidget);
    expect(focus.hasFocus, isFalse);
    subscription.cancel();
    await tester.pumpWidget(const SizedBox());
    KeyboardVisibilityTesting.setVisibilityForTesting(true);
    await tester.pump();
    expect(transitions, [true, false]);
    expect(tester.takeException(), isNull);
  });
}
