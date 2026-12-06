import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdb_trainer/src/widgets/notification_images.dart';

void main() {
  testWidgets(
    'reopening mixed content preserves text around media, table cells and explicit link actions',
    (tester) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationContent(
              '<h2>기록</h2><p>before <img src="3" alt="missing"> after <a href="https://example.invalid/read">read more</a></p>'
              '<table><tr><td>12 sets</td><td>2 kg</td></tr></table><video src="https://example.invalid/v"></video>',
              const [],
              open: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      );
      expect(find.text('missing'), findsOneWidget);
      expect(find.textContaining('before', findRichText: true), findsWidgets);
      expect(find.textContaining('after', findRichText: true), findsWidgets);
      expect(find.textContaining('12 sets', findRichText: true), findsWidgets);
      expect(find.textContaining('기록', findRichText: true), findsWidgets);
      expect(opened, isEmpty);
      await tester.tap(find.text('read more'));
      await tester.tap(find.text('동영상 열기'));
      expect(opened.map((u) => u.path), ['/read', '/v']);
    },
  );
}
