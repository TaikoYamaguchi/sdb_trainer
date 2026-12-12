import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

class PrefsProvider extends ChangeNotifier {
  bool? _commentNotification = true;
  bool? _systemNotification = true;
  bool? get commentNotification => _commentNotification;
  bool? get systemNotification => _systemNotification;
  String? _nowonplan = "";
  String? get nowonplan => _nowonplan;

  dynamic _prefs;
  SharedPreferences get prefs => _prefs;

  dynamic getprefs() async {
    _prefs = await SharedPreferences.getInstance();

    _prefs.getString('lastroutine') == null
        ? await _prefs.setString('lastroutine', '')
        : null;

    _prefs.getBool('userest') == null
        ? await _prefs.setBool('userest', false)
        : null;
    _prefs.getString('nowonplan') == null
        ? [
            await _prefs.setString('nowonplan', ''),
            _nowonplan = _prefs.getString('nowonplan')
          ]
        : _nowonplan = _prefs.getString('nowonplan');

    notifyListeners();
  }

  Future<void> getAlarmPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _commentNotification = prefs.getBool('commentNotification') ?? true;
    if (!prefs.containsKey('commentNotification')) {
      await prefs.setBool('commentNotification', true);
    }
    notifyListeners();
  }

  Future<void> setAlarmPrefs(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool('commentNotification', value)) {
      throw StateError('Could not save notification preference');
    }
    _commentNotification = value;
    notifyListeners();
  }

  Future<void> getSystemNotification() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('FCM_ENABLED') == false) return;
    final status = await Permission.notification.request();
    _systemNotification = status.isGranted;
    if (!status.isGranted) {
      await setAlarmPrefs(false);
    } else {
      notifyListeners();
    }
  }

  dynamic lastplan(dynamic value, {bool Function()? eligible}) async {
    _prefs = await SharedPreferences.getInstance();
    if (eligible?.call() == false) return;
    await _prefs.setString('lastroutine', value);
    notifyListeners();
  }

  dynamic setplan(dynamic name) async {
    await _prefs.setString('nowonplan', name);
    _nowonplan = _prefs.getString('nowonplan');

    notifyListeners();
  }
}
