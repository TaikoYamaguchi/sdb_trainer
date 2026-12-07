import 'package:flutter/foundation.dart' show internal;
import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/repository/interview_repository.dart';

@internal
bool reconcileInterviewSubmission(InterviewdataProvider provider, int epoch) =>
    InterviewdataProvider._reconcileSubmission(provider, epoch);

class InterviewdataProvider extends AccountDataNotifier {
  dynamic _interviewdataAll;
  List<String> _selectedTags = [];
  dynamic get interviewdataAll => _interviewdataAll;
  dynamic get selectedTags => _selectedTags;

  static bool _reconcileSubmission(InterviewdataProvider provider, int epoch) {
    if (!provider.accepts(epoch)) return false;
    provider.getInterviewdataFirst();
    return true;
  }

  dynamic getInterviewdataFirst() {
    final epoch = sessionEpoch;
    InterviewdataFirst.loadInterviewDataFirst().then((value) {
      if (!accepts(epoch)) return;
      _interviewdataAll = value;
      notifyListeners();
    });
  }

  dynamic addInterviewdataPage(dynamic interviewPage) {
    _interviewdataAll.interviewDatas.addAll(interviewPage.interviewDatas);
    notifyListeners();
  }

  dynamic patchInterviewLikedata(dynamic interviewData, dynamic email, dynamic status) {
    if (status == "remove") {
      _interviewdataAll.interviewDatas.indexWhere((interviewData) {
        if (interviewData.id == interviewData.id) {
          interviewData.like.remove(email);
          return true;
        } else {
          return false;
        }
      });

      notifyListeners();
    } else if (status == "append") {
      _interviewdataAll.interviewDatas.indexWhere((interviewData) {
        if (interviewData.id == interviewData.id) {
          interviewData.like.add(email);
          return true;
        } else {
          return false;
        }
      });
      notifyListeners();
    }
  }

  dynamic patchInterviewStatusdata(dynamic interviewData, dynamic email, dynamic status) {
    _interviewdataAll.interviewDatas.indexWhere((interview) {
      if (interview.id == interviewData.id) {
        interview.progress = status;
        return true;
      } else {
        return false;
      }
    });

    notifyListeners();
  }

  dynamic deleteInterviewdata(dynamic interviewId) {
    _interviewdataAll.interviewDatas
        .removeAt(_interviewdataAll.interviewDatas.indexWhere((interviewData) {
      if (interviewData.id == interviewId) {
        return true;
      } else {
        return false;
      }
    }));

    notifyListeners();
  }

  dynamic addTag(String tag) {
    _selectedTags.add(tag);

    notifyListeners();
  }

  dynamic removeTag(String tag) {
    _selectedTags.removeWhere((element) => element == tag);

    notifyListeners();
  }

  dynamic initTags() {
    _selectedTags = [];

    notifyListeners();
  }
}
