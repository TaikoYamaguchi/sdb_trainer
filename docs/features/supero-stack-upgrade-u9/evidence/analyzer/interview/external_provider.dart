import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/providers/interviewdata.dart';

class IndependentProvider extends AccountDataNotifier
    implements InterviewdataProvider {
  int refreshes = 0;
  @override
  dynamic get interviewdataAll => null;
  @override
  dynamic get selectedTags => <String>[];
  @override
  dynamic getInterviewdataFirst() {
    refreshes++;
  }

  @override
  dynamic addInterviewdataPage(dynamic page) {}
  @override
  dynamic patchInterviewLikedata(dynamic item, dynamic email, dynamic status) {}
  @override
  dynamic patchInterviewStatusdata(
    dynamic item,
    dynamic email,
    dynamic status,
  ) {}
  @override
  dynamic deleteInterviewdata(dynamic id) {}
  @override
  dynamic addTag(String tag) {}
  @override
  dynamic removeTag(String tag) {}
  @override
  dynamic initTags() {}
}
