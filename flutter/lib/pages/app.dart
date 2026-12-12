import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'dart:convert';
import 'dart:ui';
import 'package:sdb_trainer/src/widgets/notification_images.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:sdb_trainer/pages/mystat/my_stat.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/notification.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/repository/notification_repository.dart';
import 'package:sdb_trainer/repository/version_repository.dart';
import 'package:sdb_trainer/src/model/exerciseList.dart';
import 'package:sdb_trainer/src/model/exercisesdata.dart';
import 'package:sdb_trainer/src/utils/alerts.dart';
import 'package:sdb_trainer/src/utils/util.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/navigators/exercise_navi.dart';
import 'package:sdb_trainer/navigators/exSearch_navi.dart';
import 'package:sdb_trainer/navigators/profile_navi.dart';
import 'package:sdb_trainer/pages/login/login.dart';
import 'package:sdb_trainer/pages/login/signup.dart';
import 'package:sdb_trainer/pages/feed/feed.dart';
import 'package:sdb_trainer/providers/bodystate.dart';
import 'package:sdb_trainer/providers/routinetime.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/supero_version.dart';
import 'dart:math' as math;
import 'package:sdb_trainer/src/utils/workout_finish.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WorkoutRecording<App> {
  dynamic _hisProvider;
  dynamic _routinetimeProvider;
  dynamic _popProvider;
  dynamic _bodyStater;
  dynamic _loginState;
  dynamic _userProvider;
  int updatecount = 0;
  bool _isUpdateNeeded = false;
  final String iOSTestId = 'ca-app-pub-3940256099942544/2934735716';
  final String androidTestId = 'ca-app-pub-3940256099942544/6300978111';

  BannerAd? banner;

  @override
  void initState() {
    openAlert();

    super.initState();
  }

  dynamic openAlert() async {
    final order2 = await checkNoti();
    await checkVersion();

    return order2;
  }

  dynamic checkVersion() {
    var appUpdateVersion = SuperoVersion.getSuperoVersion().toString();
    VersionService.loadVersionData().then((data) {
      if (!mounted) return;
      if (data.substring(0, data.length - 1) ==
          appUpdateVersion.substring(0, appUpdateVersion.length - 1)) {
        initialExImageGet(context);
      } else {
        _isUpdateNeeded = true;
        showUpdateVersion(data, context);
      }
    });
    return 0;
  }

  dynamic checkNoti() async {
    bool isChecked = false;
    List notiBanlist;
    const storage = appStorage;
    String? storageNotiBanList = await storage.read(key: "sdb_NotiBanList");
    if (storageNotiBanList == null || storageNotiBanList == "") {
      notiBanlist = [];
    } else {
      notiBanlist = jsonDecode(storageNotiBanList);
    }
    NotificationRepository.loadNotificationdataAll().then((value) {
      if (value.notifications.isNotEmpty) {
        for (int i = 0; i < value.notifications.length; i++) {
          if (notiBanlist.contains(value.notifications[i].id)) continue;
          if (!mounted) return;
          showDialog(
              barrierDismissible: false,
              context: context,
              builder: (_) => AlertDialog(
                    insetPadding: const EdgeInsets.all(10),
                    contentPadding: EdgeInsets.zero,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.0))),
                    content: StatefulBuilder(
                      // You need this, notice the parameters below:
                      builder: (BuildContext context, StateSetter setState) {
                        var notificationdata = value.notifications[i];
                        return Container(
                          padding: const EdgeInsets.all(12.0),
                          height: MediaQuery.of(context).size.height * 0.7,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(10),
                                bottom: Radius.circular(10)),
                            color: Theme.of(context).cardColor,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              notificationdata.title,
                                              textScaler: TextScaler.linear(1.8),
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .primaryColorLight),
                                            ),
                                            Text(
                                              notificationdata.date!
                                                  .substring(2, 10),
                                              textScaler: TextScaler.linear(1.0),
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .primaryColorDark),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                      onPressed: () {
                                        Navigator.of(context,
                                                rootNavigator: true)
                                            .pop();
                                      },
                                      icon: Icon(
                                        Icons.cancel_rounded,
                                        color:
                                            Theme.of(context).primaryColorDark,
                                      ))
                                ],
                              ),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      const SizedBox(height: 8),
                                      SizedBox(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: NotificationContent(notificationdata.content.html, notificationdata.images),
                                          )),

                                      const SizedBox(height: 4.0),
                                      Column(
                                        children: [
                                          Text('Supero를 사랑해 주심에 감사합니다🤗',
                                              textScaler: TextScaler.linear(1.2),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .primaryColorDark)),
                                        ],
                                      ),
                                      //_commentContent(interviewData),
                                    ],
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Checkbox(
                                    checkColor:
                                        Theme.of(context).highlightColor,
                                    activeColor: Theme.of(context).primaryColor,
                                    side: BorderSide(
                                        width: 1,
                                        color:
                                            Theme.of(context).primaryColorDark),
                                    value: isChecked,
                                    onChanged: (newvalue) {
                                      setState(() {
                                        isChecked = !isChecked;
                                      });
                                      if (newvalue!) {
                                        addnotistorage(notificationdata.id);
                                        Navigator.of(context,
                                                rootNavigator: true)
                                            .pop();
                                      } else {
                                        removenotistorage(notificationdata.id);
                                      }
                                    },
                                  ),
                                  Text('다음부터 보지 않기',
                                      textScaler: TextScaler.linear(1.2),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .primaryColorDark)),
                                ],
                              )
                            ],
                          ),
                        );
                      },
                    ),
                  ));
        }
      }
    });
    return 0;
  }

  dynamic addnotistorage(dynamic nid) async {
    const storage = appStorage;
    String? storageNotiBanList = await storage.read(key: "sdb_NotiBanList");
    if (storageNotiBanList == null || storageNotiBanList == "") {
      List<int> listViewerBuilderString = [nid];
      await storage.write(
          key: 'sdb_NotiBanList', value: jsonEncode(listViewerBuilderString));
    } else {
      List notiBanlist = jsonDecode(storageNotiBanList);
      notiBanlist.add(nid);
      await storage.write(
          key: 'sdb_NotiBanList', value: jsonEncode(notiBanlist));
    }
  }

  dynamic removenotistorage(dynamic nid) async {
    const storage = appStorage;
    String? storageNotiBanList = await storage.read(key: "sdb_NotiBanList");
    if (storageNotiBanList == null || storageNotiBanList == "") {
    } else {
      List notiBanlist = jsonDecode(storageNotiBanList);
      notiBanlist.removeWhere((item) => item == nid);
      await storage.write(
          key: 'sdb_NotiBanList', value: jsonEncode(notiBanlist));
    }
  }

  void initialExImageGet(dynamic context) async {
    final binding = WidgetsFlutterBinding.ensureInitialized();

    binding.addPostFrameCallback((_) async {
      BuildContext context = binding.rootElement!;
      for (Exercises ex in extra_completely_new_Ex) {
        try {
          await precacheImage(AssetImage(ex.image!), context);
        } catch (e) {
          null;
        }
      }
    });
  }

  BottomNavigationBarItem _bottomNavigationBarItem(
      String iconName, String label) {
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: SvgPicture.asset("assets/svg/$iconName.svg",
            height: 20, width: 20, colorFilter: ColorFilter.mode(Theme.of(context).primaryColorDark, BlendMode.srcIn)),
      ),
      activeIcon: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: SvgPicture.asset("assets/svg/$iconName.svg",
            height: 20, width: 20, colorFilter: ColorFilter.mode(Theme.of(context).primaryColorLight, BlendMode.srcIn)),
      ),
      label: label,
    );
  }

  Widget _bottomNavigationBarwidget() {
    return Stack(
      children: [
        ClipRect(
            child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 2.0,
                  sigmaY: 2.0,
                ),
                child: Container(
                    width: double.maxFinite,
                    height: 55,
                    color: Colors.black.withAlpha(0x00)))),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).indicatorColor.withAlpha(0x9e),
            border: Border.all(width: 0.1, color: Colors.grey),
            borderRadius: const BorderRadius.only(
                topRight: Radius.circular(30), topLeft: Radius.circular(30)),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30.0),
              topRight: Radius.circular(30.0),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Theme(
                    data: Theme.of(context).copyWith(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent),
                    child: BottomNavigationBar(
                      backgroundColor: Colors.transparent,
                      type: BottomNavigationBarType.fixed,
                      selectedItemColor: Theme.of(context).primaryColorLight,
                      unselectedItemColor: Theme.of(context).primaryColorDark,
                      elevation: 0.0,
                      onTap: (int index) {
                        _bodyStater.change(index);
                      },
                      selectedFontSize: 14,
                      unselectedFontSize: 14,
                      enableFeedback: false,
                      selectedLabelStyle:
                          const TextStyle(fontWeight: FontWeight.w500),
                      currentIndex: _bodyStater.bodystate,
                      items: [
                        _bottomNavigationBarItem("search-svgrepo-com", "찾기"),
                        _bottomNavigationBarItem(
                            "dumbbell-svgrepo-com-3", "운동"),
                        _bottomNavigationBarItem("heart-svgrepo-com", "피드"),
                        _bottomNavigationBarItem("calendar-svgrepo-com", "분석"),
                        _bottomNavigationBarItem("avatar-svgrepo-com", "프로필"),
                      ],
                    ),
                  ),
                  LayoutBuilder(builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    return Center(
                      child: SizedBox(
                        width: _bodyStater.bodystate == 0 ||
                                _bodyStater.bodystate == 4
                            ? width
                            : width * 0.6,
                        child: Align(
                          alignment: _bodyStater.bodystate == 0 ||
                                  _bodyStater.bodystate == 1
                              ? Alignment.bottomLeft
                              : _bodyStater.bodystate == 2
                                  ? Alignment.bottomCenter
                                  : Alignment.bottomRight,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(30),
                                  topLeft: Radius.circular(30)),
                            ),
                            width: width * 0.2,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  WorkoutFinishEntry get workoutEntry => WorkoutFinishEntry.app;
  @override
  int get workoutIndex => _routinetimeProvider.nowonrindex;

  void recordExercise_plan() => recordAppProgram(this);

  Future<void> _showMyDialogFinish() => confirmWorkoutFinish(this);

  Widget _initialLoginWidget() {
    return Center(
      child: Column(
        children: [
          SafeArea(
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              GestureDetector(
                onTap: () {
                  userLogOut(context);
                },
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text("로그아웃",
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                ),
              )
            ]),
          ),
          const Expanded(flex: 3, child: SizedBox(height: 6)),
          Text("SUPERO",
              style: TextStyle(
                  color: Theme.of(context).primaryColorLight,
                  fontSize: 54,
                  fontWeight: FontWeight.w800)),
          Text("우리의 운동 극복 스토리",
              style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w500)),
          const Expanded(flex: 4, child: SizedBox(height: 6)),
          const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(),
          ),
          const SizedBox(height: 12),
          const Text("전세계 운동인들과 연결중...",
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
          const Expanded(flex: 1, child: SizedBox(height: 6)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _bodyStater = Provider.of<BodyStater>(context, listen: false);
    _loginState = Provider.of<LoginPageProvider>(context, listen: false);
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    _routinetimeProvider =
        Provider.of<RoutineTimeProvider>(context, listen: false);
    Provider.of<NotificationdataProvider>(context, listen: false);
    _popProvider = Provider.of<PopProvider>(context, listen: false);
    _hisProvider = Provider.of<HistorydataProvider>(context, listen: false);

    return Consumer4<BodyStater, LoginPageProvider, HistorydataProvider,
            UserdataProvider>(
        builder: (builder, provider1, provider2, provider3, provider4, child) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          switch (_bodyStater.bodystate) {
            case 1: _popProvider.popon(); break;
            case 4: _popProvider.propopon(); break;
            case 0: _popProvider.searchpopon(); break;
          }
        },
        child: Scaffold(
            body: Stack(
              children: [
                Positioned(
                    bottom: MediaQuery.of(context).size.height * 0.618 - 150,
                    left: MediaQuery.of(context).size.width * 0.618,
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [
                            Color(0xff7a28cb),
                            Color(0xff8369de),
                            Color(0xff8da0cb)
                          ])),
                    )),
                Positioned(
                    top: MediaQuery.of(context).size.height * 0.618,
                    right: MediaQuery.of(context).size.width * 0.618 - 90,
                    child: Transform.rotate(
                      angle: 8,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [
                              Color(0xff7a28cb),
                              Color(0xff7369de),
                              Color(0xff7da0cb)
                            ])),
                      ),
                    )),
                _loginState.isLogin
                    ? _userProvider.userdata == null ||
                            _hisProvider.historydataAll == null
                        ? _initialLoginWidget()
                        : IndexedStack(
                            index: _bodyStater.bodystate,
                            children: const <Widget>[
                                SearchNavigator(),
                                TabNavigator(),
                                Feed(),
                                MyStat(),
                                TabProfileNavigator()
                              ])
                    : _loginState.isSignUp
                        ? const SignUpPage()
                        : LoginPage(isUpdateNeeded: _isUpdateNeeded),
              ],
            ),
            floatingActionButton: Consumer<RoutineTimeProvider>(
                builder: (builder, provider, child) {
              return Container(
                child: (provider.isstarted && _bodyStater.bodystate != 1)
                    ? ExpandableFab(
                        distance: 105,
                        children: [
                          SizedBox(
                              width: 100,
                              height: 40,
                              child: TextButton(
                                  style: TextButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    foregroundColor:
                                        Theme.of(context).primaryColor,
                                    backgroundColor:
                                        Theme.of(context).primaryColor,
                                    textStyle: TextStyle(
                                      color:
                                          Theme.of(context).primaryColorLight,
                                    ),
                                    disabledForegroundColor:
                                        const Color.fromRGBO(246, 58, 64, 20),
                                    padding: const EdgeInsets.all(12.0),
                                  ),
                                  onPressed: () {
                                    provider.restcheck();
                                  },
                                  child: Text(
                                      provider.userest
                                          ? provider.timeron < 0
                                              ? '-${(-provider.timeron / 60).floor().toString()}:${((-provider.timeron % 60) / 10).floor().toString()}${((-provider.timeron % 60) % 10).toString()}'
                                              : '${(provider.timeron / 60).floor().toString()}:${((provider.timeron % 60) / 10).floor().toString()}${((provider.timeron % 60) % 10).toString()}'
                                          : '${(provider.routineTime / 60).floor().toString()}:${((provider.routineTime % 60) / 10).floor().toString()}${((provider.routineTime % 60) % 10).toString()}',
                                      style: TextStyle(
                                          color: (provider.userest &&
                                                  provider.timeron < 0)
                                              ? Colors.red
                                              : Theme.of(context)
                                                  .highlightColor)))),
                          Row(
                            children: [
                              ActionButton(
                                onPressed: () {
                                  _popProvider.gotoon();
                                  _bodyStater.change(1);
                                },
                                icon: const Icon(Icons.play_arrow),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              ActionButton(
                                onPressed: () {
                                  _showMyDialogFinish();
                                },
                                icon: const Icon(Icons.stop),
                              ),
                            ],
                          ),
                        ],
                      )
                    : null,
              );
            }),
            bottomNavigationBar: _loginState.isLogin
                ? _userProvider.userdata == null ||
                        _hisProvider.historydataAll == null
                    ? null
                    : _bottomNavigationBarwidget()
                : null),
      );
    });
  }
}

@immutable
class ExpandableFab extends StatefulWidget {
  const ExpandableFab({
    super.key,
    this.initialOpen,
    required this.distance,
    required this.children,
  });

  final bool? initialOpen;
  final double distance;
  final List<Widget> children;

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _open = widget.initialOpen ?? false;
    _controller = AnimationController(
      value: _open ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      curve: Curves.fastOutSlowIn,
      reverseCurve: Curves.easeOutQuad,
      parent: _controller,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    debugPrintSynchronously('deactivate');
    super.deactivate();
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      if (_open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.bottomRight,
        clipBehavior: Clip.none,
        children: [
          _buildTapToCloseFab(),
          ..._buildExpandingActionButtons(),
          _buildTapToOpenFab(),
        ],
      ),
    );
  }

  List<Widget> _buildExpandingActionButtons() {
    final children = <Widget>[];
    final count = widget.children.length;
    final step = widget.distance;
    for (var i = 0, distances = 50.0; i < count; i++, distances += step) {
      children.add(
        _ExpandingActionButton(
          directionInDegrees: 0,
          maxDistance: distances,
          progress: _expandAnimation,
          child: widget.children[i],
        ),
      );
    }
    return children;
  }

  Widget _buildTapToCloseFab() {
    return SizedBox(
      width: 56.0,
      height: 56.0,
      child: Center(
        child: Material(
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          elevation: 4.0,
          child: InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                Icons.close,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTapToOpenFab() {
    return IgnorePointer(
      ignoring: _open,
      child: AnimatedContainer(
        transformAlignment: Alignment.center,
        transform: Matrix4.diagonal3Values(
          _open ? 0.7 : 1.0,
          _open ? 0.7 : 1.0,
          1.0,
        ),
        duration: const Duration(milliseconds: 250),
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
        child: AnimatedOpacity(
          opacity: _open ? 0 : 1.0,
          curve: const Interval(0.25, 1.0, curve: Curves.easeInOut),
          duration: const Duration(milliseconds: 250),
          child: FloatingActionButton(
            onPressed: () {
              _toggle();
            },
            backgroundColor: Theme.of(context).primaryColor,
            child: Consumer<RoutineTimeProvider>(
                builder: (builder, provider, child) {
              return Text(
                  provider.userest
                      ? provider.timeron < 0
                          ? '-${(-provider.timeron / 60).floor().toString()}:${((-provider.timeron % 60) / 10).floor().toString()}${((-provider.timeron % 60) % 10).toString()}'
                          : '${(provider.timeron / 60).floor().toString()}:${((provider.timeron % 60) / 10).floor().toString()}${((provider.timeron % 60) % 10).toString()}'
                      : '${(provider.routineTime / 60).floor().toString()}:${((provider.routineTime % 60) / 10).floor().toString()}${((provider.routineTime % 60) % 10).toString()}',
                  style: TextStyle(
                      color: (provider.userest && provider.timeron < 0)
                          ? Colors.red
                          : Theme.of(context).highlightColor));
            }),
          ),
        ),
      ),
    );
  }
}

@immutable
class _ExpandingActionButton extends StatelessWidget {
  const _ExpandingActionButton({
    required this.directionInDegrees,
    required this.maxDistance,
    required this.progress,
    required this.child,
  });

  final double directionInDegrees;
  final double maxDistance;
  final Animation<double> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final offset = Offset.fromDirection(
          directionInDegrees,
          progress.value * maxDistance,
        );
        return Positioned(
          right: 4.0 + offset.dx,
          bottom: 8 + offset.dy,
          child: Transform.rotate(
            angle: (1.0 - progress.value) * math.pi / 2,
            child: child!,
          ),
        );
      },
      child: FadeTransition(
        opacity: progress,
        child: child,
      ),
    );
  }
}

@immutable
class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    this.onPressed,
    required this.icon,
  });

  final VoidCallback? onPressed;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Center(
        child: Material(
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          color: Theme.of(context).primaryColor,
          elevation: 4.0,
          child: IconButton(
            iconSize: 20,
            onPressed: onPressed,
            icon: icon,
            color: Theme.of(context).highlightColor,
          ),
        ),
      ),
    );
  }
}
