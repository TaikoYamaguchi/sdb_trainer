import 'package:flutter/cupertino.dart';

class LoginPageProvider extends ChangeNotifier {
  int _scope = 0;
  int get accountScope => _scope;
  void closeAccount() {
    _isLogin = false;
    _isSignUp = false;
    ++_scope;
    notifyListeners();
  }

  bool _isLogin = false;
  bool _isSignUp = false;
  bool get isLogin => _isLogin;
  bool get isSignUp => _isSignUp;
  change(state) {
    _isLogin = state;
    notifyListeners();
  }

  changeSignup(state) {
    _isSignUp = state;
    notifyListeners();
  }
}
