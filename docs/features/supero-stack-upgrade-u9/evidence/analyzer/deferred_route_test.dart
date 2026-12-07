import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/profile/userNotification.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/userpreference.dart';

void main() {
  for (final disposeFirst in [false, true]) {
    testWidgets('deferred notification pop with disposeFirst=$disposeFirst', (
      tester,
    ) async {
      final key = GlobalKey<NavigatorState>();
      final pop = PopProvider()
        ..profilestackup()
        ..propopon();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: key, home: const Text('first')),
      );
      key.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: pop),
              ChangeNotifierProvider(create: (_) => PrefsProvider()),
            ],
            child: const UserNotification(),
          ),
        ),
      );
      await tester.pump();
      expect(pop.profilestack, 0);
      expect(pop.isprostacking, isFalse);
      if (disposeFirst) {
        await tester.pumpWidget(
          const MaterialApp(
            key: ValueKey('replacement'),
            home: Text('replacement'),
          ),
        );
      }
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(disposeFirst ? 'replacement' : 'first'), findsOneWidget);
    });
  }
}
