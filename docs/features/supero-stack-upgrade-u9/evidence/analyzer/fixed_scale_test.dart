import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('fixed text factors retain render scale and layout under ambient scaling', (tester) async {
    const factors = [0.5, 0.7, 0.8, 0.9, 1.0, 1.1, 1.2, 1.3, 1.4, 1.5,
      1.6, 1.7, 1.8, 1.9, 2.0, 2.1, 2.4, 2.5, 2.7, 3.2, 4.0];
    for (final factor in factors) {
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.25)),
          child: Column(children: [
            Text('운동 42', textScaleFactor: factor),
            Text('운동 42', textScaler: TextScaler.linear(factor)),
          ]),
        ),
      ));
      final texts = find.byType(RichText);
      final old = tester.widget<RichText>(texts.at(0));
      final current = tester.widget<RichText>(texts.at(1));
      expect(current.textScaler.scale(14), old.textScaler.scale(14));
      expect(current.textScaler.scale(14), 14 * factor);
      expect(tester.getSize(texts.at(1)), tester.getSize(texts.at(0)));
      final oldMedia = MediaQueryData(textScaleFactor: factor);
      final newMedia = MediaQueryData(textScaler: TextScaler.linear(factor));
      expect(newMedia.textScaler.scale(21), oldMedia.textScaler.scale(21));
    }
  });
}
