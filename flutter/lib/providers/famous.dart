import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/repository/famous_repository.dart';

class FamousdataProvider extends AccountDataNotifier {
  dynamic _famousdata;
  dynamic get famousdata => _famousdata;
  dynamic _download;
  dynamic get download => _download;
  var _week = 0;
  dynamic get week => _week;
  List<String> _tags = ['기타'];
  dynamic get tags => _tags;
  dynamic _plantempweight;
  dynamic get plantempweight => _plantempweight;
  dynamic _plantempweightRatio;
  dynamic get plantempweightRatio => _plantempweightRatio;
  dynamic _plantempreps;
  dynamic get plantempreps => _plantempreps;

  dynamic weekchangepre(dynamic index) {
    _week = index;
    _download.routinedata.exercises[0].progress = index * 7;
  }

  dynamic settags(dynamic item) {
    _tags = item;
    notifyListeners();
  }

  dynamic emptytags() {
    _tags = [];
  }

  dynamic weekchange(dynamic index) {
    _week = index;
    _download.routinedata.exercises[0].progress = index * 7;
    notifyListeners();
  }

  dynamic downloadset(dynamic program) {
    _download = program;
    notifyListeners();
  }

  dynamic progresschange(dynamic progress) {
    _download.routinedata.exercises[0].progress = progress;

    notifyListeners();
  }

  dynamic getdata() {
    final epoch = sessionEpoch;
    return FamousRepository.loadFamousdata().then((value) {
      if (!accepts(epoch)) return false;
      _famousdata = value;
      notifyListeners();
      return true;
    }, onError: (Object _) => false);
  }

  dynamic patchFamousLikedata(dynamic famousEntry, dynamic email, dynamic status) {
    if (status == "remove") {
      _famousdata.famouss.indexWhere((fdata) {
        if (fdata.id == famousEntry.id) {
          fdata.like.remove(email);
          return true;
        } else {
          return false;
        }
      });
      notifyListeners();
    } else if (status == "append") {
      _famousdata.famouss.indexWhere((fdata) {
        if (fdata.id == famousEntry.id) {
          fdata.like.add(email);
          return true;
        } else {
          return false;
        }
      });
      notifyListeners();
    }
  }
}
