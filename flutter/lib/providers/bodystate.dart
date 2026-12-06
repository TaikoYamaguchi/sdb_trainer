import 'package:flutter/widgets.dart';

class BodyStater extends ChangeNotifier {
  int _bodystate = 0;
  int get bodystate => _bodystate;
  change(state) {
    _bodystate = state;
    notifyListeners();
  }
}
