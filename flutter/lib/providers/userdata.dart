import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:sdb_trainer/src/model/userdata.dart';

class UserdataProvider extends AccountDataNotifier {
  var _userdata;
  var _userKakaoEmail;
  var _userKakaoName;
  var _userKakaoImage;
  var _userKakaoGender;
  var _userFriends;
  var _userFriendsAll;
  var _userFeedData;
  var _userFontSize;
  get userdata => _userdata;
  get userKakaoEmail => _userKakaoEmail;
  get userKakaoName => _userKakaoName;
  get userKakaoImage => _userKakaoImage;
  get userKakaoGender => _userKakaoGender;
  get userFriends => _userFriends;
  get userFriendsAll => _userFriendsAll;
  get userFeedData => _userFeedData;
  get userFontSize => _userFontSize;

  Future<bool> getdata(String token) async {
    final epoch = AccountSessions.platform.epoch;
    final user = await UserService(token: token).loadUserdata();
    if (!AccountSessions.platform.current(epoch)) return false;
    setUserdata(user);
    return true;
  }

  void clearAccount() {
    _userdata = null;
    _userKakaoEmail = null;
    _userKakaoName = null;
    _userKakaoImage = null;
    _userKakaoGender = null;
    _userFriends = null;
    _userFriendsAll = null;
    _userFeedData = null;
    notifyListeners();
  }

  setUserdata(user) {
    _userdata = user;
    notifyListeners();
  }

  getFriendsdata() {
    final epoch = AccountSessions.platform.epoch;
    UserLikeFriends().getUserLikeFriends().then((value) {
      if (!AccountSessions.platform.current(epoch)) return;
      _userFriends = value;
      notifyListeners();
    });
  }

  getUsersFriendsAll() async {
    final epoch = AccountSessions.platform.epoch;
    await UserAll().getUsers().then((value) {
      if (!AccountSessions.platform.current(epoch)) return;
      _userFriendsAll = value;

      notifyListeners();
    });
    return _userFriendsAll;
  }

  getUserdata(email) {
    final epoch = AccountSessions.platform.epoch;
    UserInfo(userEmail: email).getUserByEmail().then((value) {
      if (!AccountSessions.platform.current(epoch)) return;
      _userFeedData = value;
      notifyListeners();
    });
  }

  setUserKakaoEmail(state) {
    _userKakaoEmail = state;
    notifyListeners();
  }

  setUserKakaoImageUrl(state) {
    _userKakaoImage = state;
    notifyListeners();
  }

  setUserKakaoName(state) {
    _userKakaoName = state;
    notifyListeners();
  }

  setUserWeightAdd(date, weight, weightGoal) {
    _userdata.bodyStats.add(BodyStat(
        date: date,
        weight: weight,
        weight_goal: weightGoal,
        height: _userdata.bodyStats.last.height,
        height_goal: _userdata.bodyStats.last.height_goal));
    UserBodyStatEdit(bodyStat: _userdata.bodyStats)
        .patchUserBodyStat()
        .then((user) => {_userdata = user});
    notifyListeners();
  }

  setUserWeightEdit(index, weight, weightGoal) {
    _userdata.bodyStats[index].weight = weight;
    _userdata.bodyStats[index].weight_goal = weightGoal;
    UserBodyStatEdit(bodyStat: _userdata.bodyStats)
        .patchUserBodyStat()
        .then((user) => {_userdata = user});
    notifyListeners();
  }

  setUserWeightDelete(index) {
    _userdata.bodyStats.removeAt(index);
    UserBodyStatEdit(bodyStat: _userdata.bodyStats)
        .patchUserBodyStat()
        .then((user) => {_userdata = user});
    notifyListeners();
  }

  setUserKakaoGender(state) {
    if (state.toString() == "Gender.male") {
      _userKakaoGender = true;
    } else if (state == null) {
      _userKakaoGender = null;
    } else if (state == true) {
      _userKakaoGender = true;
    } else if (state == false) {
      _userKakaoGender = false;
    } else {
      _userKakaoGender = false;
    }
    notifyListeners();
  }

  patchUserLikedata(User, status) {
    if (status == "remove") {
      _userdata.like.remove(User.email);
      _userFriends.userdatas
          .removeAt(_userFriends.userdatas.indexWhere((userdata) {
        if (userdata.email == User.email) {
          return true;
        } else {
          return false;
        }
      }));
      _userFriendsAll
          .userdatas[_userFriendsAll.userdatas.indexWhere((userdata) {
        if (userdata.email == User.email) {
          return true;
        } else {
          return false;
        }
      })]
          .liked
          .remove(userdata.email);

      notifyListeners();
    } else if (status == "append") {
      _userdata.like.add(User.email);
      notifyListeners();
      _userFriends.userdatas.add(User);
      _userFriendsAll
          .userdatas[_userFriendsAll.userdatas.indexWhere((userdata) {
        if (userdata.email == User.email) {
          return true;
        } else {
          return false;
        }
      })]
          .liked
          .add(userdata.email);

      notifyListeners();
    }
  }

  patchUserDislikedata(email, status) {
    if (status == "remove") {
      _userdata.dislike.remove(email);
      notifyListeners();
    } else if (status == "append") {
      _userdata.dislike.add(email);
      notifyListeners();
    }
  }

  Future<double> getUserFontsize() async {
    const storage = appStorage;
    _userFontSize = 1.0;
    try {
      var _fontsize = await storage.read(key: "sdb_fontSize");
      if (_fontsize != null && _fontsize != "") {
        _userFontSize = double.parse(_fontsize);
        notifyListeners();
        return double.parse(_fontsize);
      } else {
        _userFontSize = 1.0;
        notifyListeners();
        return 1.0;
      }
    } catch (e) {
      _userFontSize = 1.0;
      notifyListeners();
      return 1.0;
    }
  }

  setUserFontsize(double fontSize) async {
    const storage = appStorage;
    try {
      await storage.write(
          key: "sdb_fontSize", value: fontSize.toStringAsFixed(1));
      _userFontSize = fontSize;
    } catch (e) {
      _userFontSize = fontSize;
    }
    notifyListeners();
  }
}
