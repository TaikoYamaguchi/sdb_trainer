import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'dart:async';
import 'dart:convert';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/push_registration.dart';
import 'package:sdb_trainer/src/widgets/active_session_guard.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sdb_trainer/src/utils/firebase_fcm.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/pages/app.dart';
import 'package:sdb_trainer/providers/bodystate.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/famous.dart';
import 'package:sdb_trainer/providers/interviewdata.dart';
import 'package:sdb_trainer/providers/notification.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/routinemenu.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/staticPageState.dart';
import 'package:sdb_trainer/providers/chartIndexState.dart';
import 'package:sdb_trainer/providers/userpreference.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:sdb_trainer/src/utils/notification.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrintSynchronously("Handling a background message: ${message.messageId}");
}

Future<void> initializeAppServices() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await KakaoSdk.init(nativeAppKey: "54b807de5757a704a372c2d0539a67da");

  SharedPreferences prefs = await SharedPreferences.getInstance();
  final isNotificationEnabled = prefs.getBool('commentNotification');
  if (isNotificationEnabled != false) {
    debugPrintSynchronously("background message enable");
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  await initLocalNotificationPlugin();
  try {
    await setUpPushLifecycle();
  } catch (_) {
    // The account can still open offline. Push requires a confirmed receipt.
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAppServices();
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => LoginPageProvider()),
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ChangeNotifierProvider(create: (_) => RoutineTimeProvider()),
  ], child: const AccountProviders(child: ActiveSessionGuard(child: NotificationRoutes(child: MyApp())))));
}

class AccountProviders extends StatelessWidget {
  const AccountProviders({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.select<LoginPageProvider, int>((login) => login.accountScope);
    return MultiProvider(key: ValueKey(scope), providers: [
    ChangeNotifierProvider(create: (BuildContext context) => BodyStater()),
    ChangeNotifierProvider(
        create: (BuildContext context) => ChartIndexProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => StaticPageProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => ExercisesdataProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => UserdataProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => WorkoutdataProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => HistorydataProvider()),
    ChangeNotifierProvider(create: (BuildContext context) => PopProvider()),
    ChangeNotifierProvider(create: (BuildContext context) => PrefsProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => RoutineMenuStater()),
    ChangeNotifierProvider(
        create: (BuildContext context) => FamousdataProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => InterviewdataProvider()),
    ChangeNotifierProvider(
        create: (BuildContext context) => NotificationdataProvider()),
    ChangeNotifierProvider(create: (BuildContext context) => TempImgStorage()),
  ], child: child);
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: analytics);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();
    themeProvider.getUserFontsize();
    themeProvider.getUserTheme();
    return Center(
      child: Consumer<ThemeProvider>(builder: (context, provider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorObservers: <NavigatorObserver>[MyApp.observer],
          themeMode: themeProvider.userThemeDark == "dark"
              ? ThemeMode.dark
              : ThemeMode.light,
          theme: ThemeData(

              textTheme: Theme.of(context).textTheme.apply(
                    fontSizeFactor: themeProvider.userFontSize,
                    bodyColor: Colors.black,
                  ),
              scaffoldBackgroundColor: Colors.white,
              hintColor: Colors.white.withOpacity(0.5),
              primaryColor: const Color(0xff7a28cb), //main color
              //primaryColorBrightness: Brightness.light,
              inputDecorationTheme:
                  const InputDecorationTheme(fillColor: Colors.black12),
              cardColor: const Color(0xfff2f3f5), //cardcolor
              canvasColor: Colors.white, //backgroundcolor
              shadowColor: Colors.black,
              brightness: Brightness.light,
              primaryColorLight: Colors.black, //fontcolor
              primaryColorDark: const Color(0xFFB5B9C2), // grey color
              indicatorColor: const Color(0xfff2f3f5), // navigation color
              highlightColor: Colors.white, // in primary color text white
              textSelectionTheme: const TextSelectionThemeData(
                cursorColor: Color(0xff7a28cb),
                selectionColor: Color(0xff7a28cb),
                selectionHandleColor: Color(0xff7a28cb),
              ),
              colorScheme: ThemeData().colorScheme.copyWith(
                    primary: const Color(0xff7a28cb),
                  ),
              splashColor: Colors.transparent,
              fontFamily: 'Noto_Sans_KR'),
          darkTheme: ThemeData(

              textTheme: Theme.of(context).textTheme.apply(
                    fontSizeFactor: themeProvider.userFontSize,
                    bodyColor: Colors.white,
                  ),
              inputDecorationTheme:
                  const InputDecorationTheme(fillColor: Colors.white12),
              scaffoldBackgroundColor: Colors.black,
              hintColor: Colors.black45.withOpacity(0.3),
              primaryColor: const Color(0xff7a28cb),
              cardColor: const Color(0xff25272c),
              canvasColor: const Color(0xFF101012),
              shadowColor: Colors.black,
              primaryColorLight: Colors.white,
              primaryColorDark: const Color(0xFF717171),
              indicatorColor: const Color(0xFF212121),
              highlightColor: Colors.white,
              textSelectionTheme: const TextSelectionThemeData(
                cursorColor: Color(0xff7a28cb),
                selectionColor: Color(0xff7a28cb),
                selectionHandleColor: Color(0xff7a28cb),
              ),
              colorScheme: ThemeData().colorScheme.copyWith(
                    primary: const Color(0xff7a28cb),
                  ),
              splashColor: Colors.transparent,
              fontFamily: 'Noto_Sans_KR'),
          title: 'Flutter Demo',
          home: const App(),
        );
      }),
    );
  }
}

class NotificationRoutes extends StatefulWidget {
  const NotificationRoutes({super.key, required this.child});
  final Widget child;

  @override
  State<NotificationRoutes> createState() => _NotificationRoutesState();
}

class _NotificationRoutesState extends State<NotificationRoutes> {
  static bool _launchConsumed = false;
  late final StreamSubscription<RemoteMessage> _opened;
  late final StreamSubscription<RemoteMessage> _foreground;
  late final StreamSubscription<String> _local;
  final _recentTaps = <String>{};
  final _pending = <String, SessionSnapshot>{};
  final _handling = <String>{};

  @override
  void initState() {
    super.initState();
    _opened = FirebaseMessaging.onMessageOpenedApp.listen(_onRemote);
    _local = localNotificationResponses.listen(_onLocal);
    _foreground = FirebaseMessaging.onMessage.listen((message) async {
      final current = await _enabledOwner();
      if (current == null || !current.receipt.covers(message.sentTime) ||
          !mounted || !context.read<LoginPageProvider>().isLogin) {
        return;
      }
      _refresh(openHistory: false);
      await presentForegroundMessage(message);
    });
    if (!_launchConsumed) {
      _launchConsumed = true;
      FirebaseMessaging.instance.getInitialMessage().then((message) {
        if (message != null && mounted) _onRemote(message);
      }).catchError((Object _) {});
      localLaunchPayload().then((payload) {
        if (payload != null && mounted) _onLocal(payload);
      }).catchError((Object _) {});
    }
  }

  Future<({SessionSnapshot owner, PushRegistration receipt})?> _enabledOwner() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('FCM_ENABLED') == false || prefs.getBool('commentNotification') == false) return null;
      final receipt = await PushRegistration.read();
      final owner = await AccountSessions.platform.active();
      if (receipt == null || receipt.state != PushState.active || !receipt.matches(owner)) return null;
      return (owner: owner, receipt: receipt);
    } catch (_) {
      return null;
    }
  }

  void _onRemote(RemoteMessage message) {
    final id = message.messageId;
    final sent = message.sentTime;
    if (id != null && id.isNotEmpty && sent != null) {
      _capture(id, (receipt) => receipt.covers(sent));
    }
  }

  void _onLocal(String payload) {
    try {
      final value = jsonDecode(payload);
      if (value is! Map || value['type'] != 'feed' || value['generation'] is! int) return;
      final id = value['id'];
      if (id is String && id.isNotEmpty) _capture(id, (r) => r.generation == value['generation']);
    } on FormatException {
      return;
    }
  }

  Future<void> _capture(String id, bool Function(PushRegistration) eligible) async {
    final registration = await _enabledOwner();
    if (!mounted || registration == null || !eligible(registration.receipt) || _recentTaps.contains(id)) return;
    _pending[id] = registration.owner;
    if (_pending.length > 64) _pending.remove(_pending.keys.first);
    await _route(id);
  }

  Future<void> _route(String id) async {
    final expected = _pending[id];
    if (!mounted || expected == null || !context.read<LoginPageProvider>().isLogin || !_handling.add(id)) return;
    try {
      final current = await _enabledOwner();
      if (!mounted || current?.owner != expected || !context.read<LoginPageProvider>().isLogin) return;
      if (_recentTaps.add(id)) {
        if (_recentTaps.length > 64) _recentTaps.remove(_recentTaps.first);
        _refresh(openHistory: true);
      }
    } finally {
      _pending.remove(id);
      _handling.remove(id);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.watch<LoginPageProvider>().isLogin && _pending.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final id in _pending.keys.toList()) { _route(id); }
      });
    }
  }

  void _refresh({required bool openHistory}) {
    final history = context.read<HistorydataProvider>();
    history.getHistorydataAll();
    history.getCommentAll();
    history.getFriendsHistorydata();
    if (openHistory) context.read<BodyStater>().change(2);
  }

  @override
  void dispose() {
    _local.cancel();
    _opened.cancel();
    _foreground.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
