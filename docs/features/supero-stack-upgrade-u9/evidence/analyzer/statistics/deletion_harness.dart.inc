
class ReviewWidget extends StaticsExerciseDetails {
  final dynamic trace;
  ReviewWidget(this.trace)
      : super(exercise: trace.exercise, index: 0, origin_exercises: trace.remaining, history_id: 7);

  @override
  _StaticsExerciseDetailsState createState() => ReviewState();
}

class ReviewState extends _StaticsExerciseDetailsState {
  @override
  Widget build(BuildContext context) {
    final trace = (widget as ReviewWidget).trace;
    _userProvider = trace;
    _hisProvider = trace;
    trace.state = this;
    return const SizedBox();
  }

  void sendReview() => _editHistoryCheck();
}
