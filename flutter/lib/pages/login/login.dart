import 'package:sdb_trainer/src/utils/provider_sessions.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/model/userdata.dart' as model;
import 'package:sdb_trainer/providers/famous.dart';
import 'package:sdb_trainer/providers/notification.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/userpreference.dart';
import 'package:sdb_trainer/src/model/exercisesdata.dart';
import 'package:sdb_trainer/src/utils/util.dart';
import 'package:sdb_trainer/pages/login/userFind.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:sdb_trainer/providers/bodystate.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:provider/provider.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:sdb_trainer/src/utils/google_account_prompt.dart';
import 'package:transition/transition.dart';
import 'package:sdb_trainer/providers/workoutdata.dart';
import 'package:sdb_trainer/src/utils/firebase_fcm.dart';
import 'dart:async';
import 'dart:convert';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:firebase_analytics/firebase_analytics.dart';

class LoginPage extends StatefulWidget {
  final bool isUpdateNeeded;
  final GoogleAccountPrompt? googlePrompt;
  const LoginPage({super.key, required this.isUpdateNeeded, this.googlePrompt});

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  dynamic _loginState;
  dynamic _userProvider;
  bool isLoading = false;
  bool _retryRestore = false;
  SessionAttempt? _attempt;
  bool _isEmailLogin = false;
  bool _isiOS = false;
  TextEditingController _userEmailCtrl = TextEditingController(text: "");
  TextEditingController _userPasswordCtrl = TextEditingController(text: "");
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: analytics);

  @override
  void initState() {
    _userEmailCtrl = TextEditingController(text: "");
    _userPasswordCtrl = TextEditingController(text: "");
    Future.delayed(Duration.zero, () async {
      if (mounted) await _storageLoginCheck();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _loginState = Provider.of<LoginPageProvider>(context, listen: false);
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    _isiOS = foundation.defaultTargetPlatform == foundation.TargetPlatform.iOS;

    return Scaffold(
      key: _scaffoldKey,
      body: Container(
          color: const Color(0xFF101012),
          child: Center(
              child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Expanded(flex: 3, child: SizedBox(height: 6)),
                  Text("SUPERO",
                      style: TextStyle(
                          color: Theme.of(context).highlightColor,
                          fontSize: 54,
                          fontWeight: FontWeight.w800)),
                  Text("우리의 운동 극복 스토리",
                      style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w500)),
                  const Expanded(flex: 3, child: SizedBox(height: 6)),
                  if (_retryRestore)
                    TextButton(onPressed: isLoading ? null : _storageLoginCheck, child: const Text('계정 복원 다시 시도')),
                  _isEmailLogin ? _emailWidget() : Container(),
                  const SizedBox(height: 8),
                  _isEmailLogin ? _passwordWidget() : Container(),
                  const SizedBox(height: 14),
                  _isEmailLogin ? _signInUpButton("로그인", context) : Container(),
                  const SizedBox(height: 14),
                  //_isEmailLogin
                  //    ? _signInUpButton("회원가입", context)
                  //    : Container(),
                  _isEmailLogin
                      ? Container()
                      : _loginSocialButton("kakao", context),
                  _isEmailLogin
                      ? Container()
                      : _loginSocialButton("google", context),
                  _isEmailLogin
                      ? Container()
                      : _isiOS
                          ? _loginSocialButton("apple", context)
                          : Container(),
                  _emailLoginButton(context),
                  const SizedBox(height: 42),
                  _isEmailLogin ? _findUser(context) : Container()
                ]),
          ))),
    );
  }

  Widget _loginSocialButton(String content, context) {
    final Map<String, String> loginList = <String, String>{
      "kakao": 'assets/svg/kakao.png',
      "google":
          _isiOS ? 'assets/svg/google_ios.png' : 'assets/svg/google_and.png',
      "apple": 'assets/svg/apple_ios.png',
    };

    return InkWell(
      child: IconButton(
        icon: Image.asset(
          loginList[content]!,
        ),
        constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width, minHeight: 70),
        onPressed: () {
          switch (content) {
            case "kakao":
              _loginButtonPressed();
              break;
            case "google":
              _loginGooglePressed();
              break;
            case "apple":
              _loginApplePressed();
              break;
          }
        },
      ),
    );
  }

  Widget _findUser(dynamic context) {
    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.blueAccent,
              textStyle: TextStyle(
                color: Theme.of(context).primaryColorLight,
              ),
              disabledForegroundColor: const Color(0xFF101012),
              padding: const EdgeInsets.all(8.0),
            ),
            onPressed: () => isLoading
                ? null
                : Navigator.push(
                    context,
                    Transition(
                        child: UserFindPage(),
                        transitionEffect: TransitionEffect.RIGHT_TO_LEFT)),
            child: Text(isLoading ? 'loading in.....' : "계정을 잊어버리셨나요?",
                style: const TextStyle(fontSize: 14.0, color: Colors.grey))));
  }

  Widget _emailLoginButton(dynamic context) {
    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.blueAccent,
              backgroundColor: const Color(0xFF101012),
              textStyle: const TextStyle(
                color: Colors.grey,
              ),
              disabledForegroundColor: const Color(0xFF101012),
              padding: const EdgeInsets.all(4.0),
            ),
            onPressed: () => isLoading
                ? null
                : setState(() {
                    _isEmailLogin = !_isEmailLogin;
                  }),
            child: Text(_isEmailLogin ? '홈으로 돌아가기' : "이메일로 로그인 하기",
                style: const TextStyle(fontSize: 14.0, color: Colors.grey))));
  }

  Widget _emailWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: TextFormField(
          controller: _userEmailCtrl,
          decoration: InputDecoration(
              prefixIcon: const Icon(Icons.email, color: Colors.white),
              labelText: "이메일",
              labelStyle: const TextStyle(color: Colors.white),
              border: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(5.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(5.0),
              ),
              fillColor: Colors.white),
          style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _passwordWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: TextFormField(
          controller: _userPasswordCtrl,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          obscuringCharacter: "*",
          decoration: InputDecoration(
              prefixIcon:
                  const Icon(Icons.vpn_key_rounded, color: Colors.white),
              labelText: "비밀번호",
              labelStyle: const TextStyle(color: Colors.white),
              border: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(5.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(5.0),
              ),
              fillColor: Colors.white),
          style: const TextStyle(color: Colors.white)),
    );
  }

  Future<void> _runLogin(Future<void> Function(SessionAttempt) operation, {LoginProvider? provider}) async {
    if (isLoading) return;
    setState(() => isLoading = true);
    try {
      final attempt = await AccountSessions.platform.begin();
      if (!mounted) { AccountSessions.platform.cancel(attempt); return; }
      _attempt = attempt;
      if (provider == null) {
        await operation(attempt);
      } else {
        await ProviderSessions.run(provider,
            valid: () => mounted && AccountSessions.platform.current(attempt.epoch),
            accepted: () => _attempt == null && AccountSessions.platform.current(attempt.epoch),
            handoff: () => operation(attempt));
      }
    } catch (_) {
      if (mounted) showToast('로그인할 수 없습니다. 다시 시도해주세요.');
    } finally {
      final unfinished = _attempt;
      if (unfinished != null) AccountSessions.platform.cancel(unfinished);
      _attempt = null;
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _social(SessionAttempt attempt, String email,
      {String? name, String? photo, Object? gender}) async {
    if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
    try {
      final result = await UserLoginKakao(userEmail: email).loginKakaoUser(attempt);
      await _finishLogin(attempt, result);
    } on SocialAccountMissing {
      if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
      _userProvider.setUserKakaoEmail(email);
      _userProvider.setUserKakaoName(name);
      _userProvider.setUserKakaoImageUrl(photo);
      _userProvider.setUserKakaoGender(gender);
      _loginState.changeSignup(true);
    }
  }

  Future<void> _loginButtonPressed() => _runLogin((attempt) async {
    var authorized = false;
    if (await AuthApi.instance.hasToken()) {
      try {
        await UserApi.instance.accessTokenInfo();
        authorized = true;
      } on KakaoException catch (error) {
        if (!error.isInvalidTokenError()) rethrow;
      }
    }
    if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
    if (!authorized) {
      try {
        final hasTalk = await isKakaoTalkInstalled();
        if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
        if (hasTalk) {
          try {
            await UserApi.instance.loginWithKakaoTalk();
          } catch (error) {
            if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
            if (_kakaoCanceled(error)) rethrow;
            await UserApi.instance.loginWithKakaoAccount();
          }
        } else {
          await UserApi.instance.loginWithKakaoAccount();
        }
      } catch (error) {
        if (_kakaoCanceled(error)) return;
        rethrow;
      }
    }
    if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
    final account = await UserApi.instance.me();
    final email = account.kakaoAccount?.email;
    if (email != null) {
      await _social(attempt, email, name: account.kakaoAccount?.name,
        photo: account.properties?['profile_image'], gender: account.kakaoAccount?.gender);
    }
  }, provider: LoginProvider.kakao);

  bool _kakaoCanceled(Object error) =>
      (error is PlatformException && error.code == 'CANCELED') ||
      (error is KakaoAuthException && error.error == AuthErrorCause.accessDenied);

  Future<void> _loginGooglePressed() => _runLogin((attempt) async {
    final account = await (widget.googlePrompt ?? GoogleAccountPrompt.platform).select();
    if (account != null) await _social(attempt, account.email, name: account.name, photo: account.photo);
  }, provider: LoginProvider.google);

  Future<void> _loginApplePressed() => _runLogin((attempt) async {
    final credential = await SignInWithApple.getAppleIDCredential(scopes: [
      AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName,
    ]);
    if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
    final user = await firebase.FirebaseAuth.instance.signInWithCredential(
      firebase.OAuthProvider('apple.com').credential(idToken: credential.identityToken,
          accessToken: credential.authorizationCode));
    final email = user.user?.email;
    if (email != null) await _social(attempt, email, name: credential.givenName);
  }, provider: LoginProvider.apple);

  Widget _signInUpButton(String content, context) {
    final Map<String, Color> loginColor = <String, Color>{
      "로그인": Theme.of(context).cardColor,
      "회원가입": Theme.of(context).primaryColor,
    };

    return SizedBox(
        width: MediaQuery.of(context).size.width,
        height: 53,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 0.0),
          child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: loginColor[content],
                backgroundColor: loginColor[content],
                textStyle: TextStyle(
                  color: Theme.of(context).primaryColorLight,
                ),
                disabledForegroundColor: loginColor[content],
                padding: const EdgeInsets.all(8.0),
              ),
              onPressed: () => isLoading
                  ? null
                  : content == "로그인"
                      ? _loginCheck(context)
                      : [
                          _loginState.changeSignup(true),
                          _userProvider.setUserKakaoEmail("test")
                        ],
              child: Text(isLoading ? 'loggin in.....' : content,
                  style: TextStyle(
                      fontSize: 20.0,
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.w400))),
        ));
  }

  Future<void> _loginCheck(BuildContext context) => _runLogin((attempt) async {
    final email = _userEmailCtrl.text;
    final result = await UserLogin(userEmail: email, password: _userPasswordCtrl.text).loginUser(attempt);
    await _finishLogin(attempt, result);
  });

  Future<void> _finishLogin(SessionAttempt attempt, model.User user) async {
    if (!mounted || !AccountSessions.platform.current(attempt.epoch)) return;
    await initializeAccountProviders(context, user, attempt.epoch, onAuthorized: () { AccountSessions.platform.acknowledge(attempt); _attempt = null; });
  }

  Future<void> _storageLoginCheck() async {
    if (isLoading) return;
    setState(() { isLoading = true; _retryRestore = false; });
    try {
      final user = await AccountSessions.platform.restore(UserService.verifySession, onAttempt: (attempt) {
        if (mounted) {
          _attempt = attempt;
        } else {
          AccountSessions.platform.cancel(attempt);
        }
      });
      if (!mounted) return;
      if (user != null) {
        await initializeAccountProviders(context, user, AccountSessions.platform.epoch, onAuthorized: () {
          final attempt = _attempt;
          if (attempt != null) AccountSessions.platform.acknowledge(attempt);
          _attempt = null;
        });
      } else {
        await ProviderSessions.clear();
        if (!mounted) return;
        _userProvider.clearAccount();
        _loginState.change(false);
        _loginState.changeSignup(false);
      }
    } catch (_) {
      if (!mounted) return;
      _userProvider.clearAccount();
      _loginState.change(false);
      _loginState.changeSignup(false);
      setState(() => _retryRestore = true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    final attempt = _attempt;
    if (attempt != null) AccountSessions.platform.cancel(attempt);
    _userEmailCtrl.dispose();
    _userPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    foundation.debugPrintSynchronously('deactivate');
    super.deactivate();
  }
}

Future<void> initializeAccountProviders(BuildContext context, model.User user, int epoch, {VoidCallback? onAuthorized}) async {
  final exercises = context.read<ExercisesdataProvider>();
  final raw = await appStorage.read(key: 'sdb_HomeExList');
  final home = raw == null || raw.isEmpty ? ['바벨 스쿼트', '바벨 데드리프트', '바벨 벤치 프레스']
      : List<String>.from(jsonDecode(raw)).map((e) => namechange[e] as String? ?? e).toList();
  if (!context.mounted || !AccountSessions.platform.current(epoch)) return;
  final normalized = jsonEncode(home);
  if (raw != normalized) await appStorage.write(key: 'sdb_HomeExList', value: normalized);
  if (!context.mounted || !AccountSessions.platform.current(epoch)) return;
  exercises.putHomeExList(home);
  final accounts = context.read<UserdataProvider>();
  final history = context.read<HistorydataProvider>();
  final preferences = context.read<PrefsProvider>();
  final timer = context.read<RoutineTimeProvider>();
  final login = context.read<LoginPageProvider>();
  final body = context.read<BodyStater>();
  accounts.setUserdata(user);
  accounts.getUsersFriendsAll();
  accounts.getFriendsdata();
  history.getdata();
  history.getHistorydataAll();
  history.getCommentAll();
  history.getFriendsHistorydata();
  exercises.getdata();
  context.read<WorkoutdataProvider>().getdata();
  context.read<FamousdataProvider>().getdata();
  context.read<NotificationdataProvider>().getdata();
  onAuthorized?.call();
  body.change(1);
  login.changeSignup(false);
  final messenger = ScaffoldMessenger.maybeOf(context);
  login.change(true);
  unawaited(_restoreWorkoutTimer(timer, epoch, messenger));
  try {
    await preferences.getprefs();
    await preferences.getAlarmPrefs();
    if (!AccountSessions.platform.current(epoch)) return;
    await preferences.getSystemNotification();
    if (!AccountSessions.platform.current(epoch)) return;
    await FirebaseAnalytics.instance.setUserId(id: user.email);
    if (AccountSessions.platform.current(epoch)) await fcmSetting();
  } catch (_) {
    if (AccountSessions.platform.current(epoch)) showToast('알림 설정을 완료할 수 없습니다.');
  }
}

Future<void> _restoreWorkoutTimer(
  RoutineTimeProvider timer,
  int epoch,
  ScaffoldMessengerState? messenger,
) async {
  try {
    await Future.wait<void>([timer.routineInitialCheck(), timer.getrest()]);
  } catch (_) {
    if (AccountSessions.platform.current(epoch) && messenger?.mounted == true) {
      messenger!.showSnackBar(SnackBar(
        content: const Text('운동 타이머 설정을 복원하지 못했습니다.'),
        action: SnackBarAction(
          label: '다시 시도',
          onPressed: () {
            if (messenger.mounted && AccountSessions.platform.current(epoch)) {
              unawaited(_restoreWorkoutTimer(timer, epoch, messenger));
            }
          },
        ),
      ));
    }
  }
}
