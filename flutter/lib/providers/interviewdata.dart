import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/repository/interview_repository.dart';

class InterviewdataProvider extends AccountDataNotifier {
  dynamic _interviewdataAll;
  List<String> _selectedTags = [];
  dynamic get interviewdataAll => _interviewdataAll;
  dynamic get selectedTags => _selectedTags;

  dynamic getInterviewdataFirst() {
    InterviewdataFirst.loadInterviewDataFirst().then((value) {
      _interviewdataAll = value;
      notifyListeners();
    });
  }

  dynamic addInterviewdataPage(dynamic InterviewDataList) {
    _interviewdataAll.interviewDatas.addAll(InterviewDataList.interviewDatas);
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

  dynamic deleteInterviewdata(dynamic interview_id) {
    _interviewdataAll.interviewDatas
        .removeAt(_interviewdataAll.interviewDatas.indexWhere((interviewData) {
      if (interviewData.id == interview_id) {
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
