import 'package:material_ui/material_ui.dart';

class PopProvider extends ChangeNotifier {
  bool _goto = false;
  bool get goto => _goto;
  bool _gotolast = false;
  bool get gotolast => _gotolast;
  int _exstack = 0;
  int get exstack => _exstack;
  int _profilestack = 0;
  int get profilestack => _profilestack;
  int _searchstack = 0;
  int get searchstack => _searchstack;

  bool _isstacking = false;
  bool get isstacking => _isstacking;
  bool _isprostacking = false;
  bool get isprostacking => _isprostacking;
  bool _issearchstacking = false;
  bool get issearchstacking => _issearchstacking;

  bool _tutorpop = false;
  bool get tutorpop => _tutorpop;

  dynamic gotoon() {
    _goto = true;
    notifyListeners();
  }

  dynamic gotoonlast() {
    _gotolast = true;
    notifyListeners();
  }

  dynamic gotooff() {
    _goto = false;
    _gotolast = false;
    notifyListeners();
  }

  dynamic tutorpopon() {
    _tutorpop = true;
    notifyListeners();
  }

  dynamic tutorpopoff() {
    _tutorpop = false;
  }

  dynamic popon() {
    _exstack == 0 ? null : _isstacking = true;
    notifyListeners();
  }

  dynamic popoff() {
    _isstacking = false;
  }

  dynamic searchpopon() {
    _searchstack == 0 ? null : _issearchstacking = true;
    notifyListeners();
  }

  dynamic searchpopoff() {
    _issearchstacking = false;
  }

  dynamic exstackup(dynamic order) {
    _exstack = order;
  }

  dynamic exstackdown() {
    _exstack--;
  }

  dynamic profilestackup() {
    _profilestack++;
  }

  dynamic profilestackdown() {
    _profilestack--;
  }

  dynamic searchstackup() {
    _searchstack++;
  }

  dynamic searchstackdown() {
    _searchstack == 0 ? null : _searchstack--;
  }

  dynamic propopon() {
    _profilestack == 0 ? null : _isprostacking = true;
    notifyListeners();
  }

  dynamic propopoff() {
    _isprostacking = false;
  }
}
