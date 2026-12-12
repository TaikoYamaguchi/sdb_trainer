import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

// Both workout completion paths persist to the same platform preference.
class LastRoutinePreference {
  static int _version = 0;
  static int get version => _version;
  static Future<void>? _writing;
  static final _finish = Object();

  // Preserve virtual dispatch to the provider's original one-argument API.
  static Future<void> forFinish(int version, bool Function() eligible, FutureOr<dynamic> Function() save) async {
    if (version != _version || !eligible()) return;
    await runZoned(save, zoneValues: {_finish: (version: version, eligible: eligible)});
  }

  static bool get canNotify {
    final scope = Zone.current[_finish] as ({int version, bool Function() eligible})?;
    return scope?.eligible() ?? true;
  }

  static Future<void> initialize() =>
      _writing ?? write('', ifAbsent: true);

  static Future<void> write(String value, {bool ifAbsent = false}) {
    final scope = Zone.current[_finish] as ({int version, bool Function() eligible})?;
    final expectedVersion = scope?.version;
    final eligible = scope?.eligible;
    if ((expectedVersion != null && expectedVersion != _version) || eligible?.call() == false) {
      return Future.value();
    }
    final previous = _writing;
    final revision = ++_version;
    Future<void> save() async {
      final prefs = await SharedPreferences.getInstance();
      if (revision != _version || eligible?.call() == false || (ifAbsent && prefs.containsKey('lastroutine'))) return;
      await prefs.setString('lastroutine', value);
    }
    final result = previous == null ? save() : previous.then((_) => save(),
        onError: (Object _, StackTrace _) => save());
    _writing = result;
    return result.whenComplete(() {
      if (identical(_writing, result)) _writing = null;
    });
  }
}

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

    if (_prefs.getString('lastroutine') == null) {
      await LastRoutinePreference.initialize();
    }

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

  dynamic lastplan(dynamic value) async {
    await Future.wait([
      LastRoutinePreference.write(value),
      SharedPreferences.getInstance().then<void>((prefs) { _prefs = prefs; }),
    ]);
    if (LastRoutinePreference.canNotify) notifyListeners();
  }

  dynamic setplan(dynamic name) async {
    await _prefs.setString('nowonplan', name);
    _nowonplan = _prefs.getString('nowonplan');

    notifyListeners();
  }
}
