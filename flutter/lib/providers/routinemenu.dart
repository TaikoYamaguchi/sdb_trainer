import 'package:flutter/widgets.dart';

class RoutineMenuStater extends ChangeNotifier {
  int _menustate = 0;
  int get menustate => _menustate;
  bool _ispositive = true;
  bool get ispositive => _ispositive;
  bool _ismodechecked = false;
  bool get ismodechecked => _ismodechecked;
  bool _plansetting = false;
  bool get plansetting => _plansetting;

  dynamic change(dynamic state) {
    _menustate = state;
    notifyListeners();
  }

  dynamic boolchange() {
    _ispositive = !_ispositive;
    notifyListeners();
  }

  dynamic boolchangeto(dynamic boolto) {
    _ispositive = boolto;
  }

  dynamic planset() {
    _plansetting = !_plansetting;
    notifyListeners();
  }

  dynamic modecheck() {
    _ismodechecked = !_ismodechecked;
    notifyListeners();
  }

  dynamic modereset() {
    _ismodechecked = false;
  }
}
