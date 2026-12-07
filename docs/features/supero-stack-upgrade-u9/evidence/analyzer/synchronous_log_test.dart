import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('diagnostics preserve synchronous zone output, including multiline messages', () {
    final rows = <String>[];
    runZoned(() {
      for (final value in [null, 3, {'set': 2}, '운동\n완료']) {
        print(value);
        expect(rows.length.isOdd, isTrue);
        debugPrintSynchronously('$value');
        expect(rows.last, rows[rows.length - 2]);
      }
    }, zoneSpecification: ZoneSpecification(print: (_, _, _, text) => rows.add(text)));
    expect(rows.length, 8);
  });
}
