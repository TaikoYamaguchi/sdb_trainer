import 'package:flutter_test/flutter_test.dart';
import 'package:sdb_trainer/pages/app.dart';
import 'package:sdb_trainer/pages/search/exercise_guide.dart';
import 'package:sdb_trainer/pages/search/routine_bank.dart';
import 'selectors.dart' as uses;

void main() {
  test('late-bound widget state callbacks remain accessible', () {
    final state = const RoutineBank().createState();
    expect(uses.lateBound4(const App().createState()), isA<Function>());
    expect(uses.lateBound67(ExerciseGuide(eindex: 0).createState()), isA<Function>());
    expect(uses.lateBound71(state), isA<Function>());
    expect(uses.lateBound72(state), isA<Function>());
    expect(uses.lateBound73(state), isA<Function>());
  });
}
