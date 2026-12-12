import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/src/utils/workout_finish.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/src/utils/firebaseAnalyticsService.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class ExStartButton extends StatefulWidget {
  int rindex;
  int pindex;
  ExStartButton({super.key, required this.rindex, required this.pindex});

  @override
  State<ExStartButton> createState() => _ExStartButtonState();
}

class _ExStartButtonState extends State<ExStartButton> with WorkoutRecording<ExStartButton> {
  dynamic _workoutProvider;
  dynamic _routinetimeProvider;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _workoutProvider = Provider.of<WorkoutdataProvider>(context, listen: false);
    _routinetimeProvider =
        Provider.of<RoutineTimeProvider>(context, listen: false);


    return _exStartButton();
  }

  Widget _exStartButton() {
    return Container(child:
        Consumer<RoutineTimeProvider>(builder: (builder, provider, child) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: (provider.nowonrindex != widget.rindex) &&
                    _routinetimeProvider.isstarted
                ? Color(0xFF212121)
                : provider.buttoncolor,
            textStyle: const TextStyle()),
        onPressed: () {
          (provider.nowonrindex != widget.rindex) &&
                  _routinetimeProvider.isstarted
              ? null
              : [
                  if (_routinetimeProvider.isstarted)
                    {_showMyDialogFinish()}
                  else
                    {
                      FirebaseAnalyticsService.logCustomEvent("Workout Start"),
                      _routinetimeProvider.resettimer(_workoutProvider
                          .workoutdata
                          .routinedatas[widget.rindex]
                          .exercises[widget.pindex]
                          .rest),
                      provider.routinecheck(widget.rindex)
                    }
                ];
        },
        child: Text(
          (provider.nowonrindex != widget.rindex) &&
                  _routinetimeProvider.isstarted
              ? '다른 루틴 수행중'
              : provider.routineButton,
          style: TextStyle(color: Colors.white),
        ),
      );
    }));
  }

  @override
  WorkoutFinishEntry get workoutEntry => WorkoutFinishEntry.startButton;
  @override
  int get workoutIndex => widget.rindex;

  Future<void> _showMyDialogFinish() => confirmWorkoutFinish(this);

  @override
  void dispose() {
    debugPrintSynchronously('dispose');
    super.dispose();
  }

  @override
  void deactivate() {
    debugPrintSynchronously('deactivate');
    super.deactivate();
  }
}
