import 'package:flutter/widgets.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';

class ThemeProvider extends ChangeNotifier {
  dynamic _userFontSize;
  dynamic _userThemeDark;
  dynamic get userFontSize => _userFontSize;
  dynamic get userThemeDark => _userThemeDark;

  Future<double> getUserFontsize() async {
    const storage = appStorage;
    _userFontSize = 0.8;
    try {
      var fontSize = await storage.read(key: "sdb_fontSize");
      if (fontSize != null && fontSize != "") {
        _userFontSize = double.parse(fontSize);
        notifyListeners();
        return double.parse(fontSize);
      } else {
        _userFontSize = 0.8;
        notifyListeners();
        return 0.8;
      }
    } catch (e) {
      _userFontSize = 0.8;
      notifyListeners();
      return 0.8;
    }
  }

  dynamic setUserFontsize(double fontSize) async {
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

  Future<String> getUserTheme() async {
    const storage = appStorage;
    _userThemeDark = "white";
    try {
      var userThemeStorage = await storage.read(key: "sdb_theme");
      if (userThemeStorage != null && userThemeStorage != "") {
        if (userThemeStorage != "dark" && userThemeStorage != "white") {
          _userThemeDark = "white";
        } else {
          _userThemeDark = userThemeStorage;
        }
        notifyListeners();

        return userThemeStorage;
      } else {
        _userThemeDark = "white";
        notifyListeners();
        return "white";
      }
    } catch (e) {
      _userThemeDark = "white";
      notifyListeners();
      return "white";
    }
  }

  dynamic setUserTheme(String theme) async {
    const storage = appStorage;
    try {
      await storage.write(key: "sdb_theme", value: theme);
      _userThemeDark = theme;
    } catch (e) {
      _userThemeDark = theme;
    }
    notifyListeners();
  }
}
