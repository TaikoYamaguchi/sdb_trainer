import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'dart:async';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/src/utils/util.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/repository/history_repository.dart';
import 'package:sdb_trainer/src/model/historydata.dart' as hisdata;
import 'package:sdb_trainer/src/model/workoutdata.dart' as wod;
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sdb_trainer/providers/themeMode.dart';

// ignore: must_be_immutable
class StaticsExerciseDetails extends StatefulWidget {
  hisdata.Exercises exercise;
  int index;
  List<hisdata.Exercises> origin_exercises;
  int history_id;

  StaticsExerciseDetails(
      {super.key,
      required this.exercise,
      required this.index,
      required this.origin_exercises,
      required this.history_id});

  @override
  _StaticsExerciseDetailsState createState() => _StaticsExerciseDetailsState();
}

class _StaticsExerciseDetailsState extends State<StaticsExerciseDetails> {
  dynamic _userProvider;
  dynamic _hisProvider;
  double top = 0;
  double bottom = 0;
  double? weight;
  int? reps;
  List<TextEditingController> weightController = [];
  List<TextEditingController> repsController = [];
  var runtime = 0;
  Timer? timer1;
  late List<hisdata.Exercises> exerciseList = [];
  late hisdata.Exercises _draft;
  int _revision = 0;

  int? _sourceFeed;

  List<dynamic> _feeds(HistorydataProvider provider) => [
    provider.historydata, provider.historydataAll, provider.historydataFriends,
    provider.historydataUserEmail, provider.historydataAllforChange,
  ];

  hisdata.SDBdata? _matchingRecord(dynamic feed) {
    if (feed is! hisdata.SDBdataList) return null;
    return feed.sdbdatas.where((row) =>
        row.id == widget.history_id && row.user_email == _draftOwner).singleOrNull;
  }

  int _selectedIndex(List<hisdata.Exercises> current) {
    final original = widget.exercise;
    final slot = statisticsExerciseSlot(original);
    final exact = current.indexWhere((item) => identical(statisticsExerciseSlot(item), slot));
    if (exact >= 0) return exact;
    // A refreshed feed has fresh objects. Only rebind an unambiguous exercise.
    bool sameExercise(hisdata.Exercises item) => item.name == original.name &&
        item.date == original.date && item.isCardio == original.isCardio;
    if (widget.origin_exercises.where(sameExercise).length != 1 ||
        current.where(sameExercise).length != 1) {
      return -1;
    }
    return current.indexWhere(sameExercise);
  }

  String? _draftOwner;
  int _draftEpoch = 0;

  void _editDraft(VoidCallback edit) {
    setState(() {
      _revision++;
      edit();
    });
  }

  dynamic _themeProvider;
  Duration initialTimer = const Duration();

  @override
  void initState() {
    super.initState();
    _draft = copyStatisticsExercise(widget.exercise);
  }

  @override
  void didUpdateWidget(StaticsExerciseDetails oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.history_id != widget.history_id || oldWidget.index != widget.index ||
        !identical(oldWidget.exercise, widget.exercise) ||
        !identical(oldWidget.origin_exercises, widget.origin_exercises)) {
      _draft = copyStatisticsExercise(widget.exercise);
      _revision++;
      _sourceFeed = null;
      _draftOwner = null;
      weightController.clear();
      repsController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    _hisProvider = Provider.of<HistorydataProvider>(context, listen: false);
    _themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    if (_draftOwner == null && _userProvider.userdata?.email is String) {
      _draftOwner = _userProvider.userdata.email;
      _draftEpoch = AccountSessions.platform.epoch;
      final feeds = _feeds(_hisProvider);
      for (var i = 0; i < feeds.length; i++) {
        if (identical(_matchingRecord(feeds[i])?.exercises, widget.origin_exercises)) {
          _sourceFeed = i;
          break;
        }
      }
    }
    return Scaffold(
      appBar: _appbarWidget(),
      body: _exercisedetailWidget(),
    );
  }

  Widget _buildContainer(Widget picker) {
    return Container(
      height: 280,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        color: CupertinoColors.white,
      ),
      padding: const EdgeInsets.only(top: 6.0),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Container(
              height: 6.0,
              width: 80.0,
              decoration: BoxDecoration(
                  color: Theme.of(context).primaryColorDark,
                  borderRadius: const BorderRadius.all(Radius.circular(8.0))),
            ),
          ),
          DefaultTextStyle(
            style: const TextStyle(
              color: CupertinoColors.black,
              fontSize: 22.0,
            ),
            child: GestureDetector(
              onTap: () {},
              child: SafeArea(
                top: false,
                child: picker,
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _appbarWidget() {
    return PreferredSize(
        preferredSize: const Size.fromHeight(40.0), // here the desired height
        child: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_outlined),
            color: Theme.of(context).primaryColorLight,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("",
                  style: TextStyle(color: Theme.of(context).primaryColorLight)),
              GestureDetector(
                  onTap: () {
                    _deleteExerciseCheck();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: Text("운동 삭제",
                        textScaler: TextScaler.linear(1.3),
                        style: TextStyle(
                            color: Theme.of(context).primaryColorLight)),
                  )),
            ],
          ),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  Widget _exercisedetailWidget() {
    bool btnDisabled = false;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      onPanUpdate: (details) {
        if (details.delta.dx > 20 && btnDisabled == false) {
          btnDisabled = true;
          Navigator.of(context).pop();
          debugPrintSynchronously("Dragging in +X direction");
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        height: MediaQuery.of(context).size.height,
        child:
            Consumer<HistorydataProvider>(builder: (builder, provider, child) {
          final name = _draft.name;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.max,
            children: [
              SizedBox(
                  height: 130,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      name.length < 8
                          ? Text(
                              name,
                              textScaler: TextScaler.linear(4.0),
                              style: TextStyle(
                                  color: Theme.of(context).primaryColorLight),
                            )
                          : Text(
                              name,
                              textScaler: TextScaler.linear(2.7),
                              style: TextStyle(
                                  color: Theme.of(context).primaryColorLight),
                            ),
                      Text(
                        "Best 1RM: ${_draft.onerm!.toStringAsFixed(1)}/${_draft.goal!.toStringAsFixed(1)}${_userProvider.userdata?.weight_unit ?? ""}",
                        textScaler: TextScaler.linear(1.7),
                        style: TextStyle(
                            color: Theme.of(context).primaryColorDark),
                      )
                    ],
                  )),
              Expanded(
                  child: _draft.isCardio!
                      ? _cardioExerciseDetailBodyWidget()
                      : _exerciseDetailBodyWidget()),
              Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                              child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                textStyle: const TextStyle(fontSize: 20)),
                            onPressed: () {
                              if (true) {
                                _editHistoryCheck();
                              }
                            },
                            child: const Text("운동 수정 하기"),
                          )),
                        ],
                      ),
                    ],
                  )),
            ],
          );
        }),
      ),
    );
  }

  Widget _exerciseDetailBodyWidget() {
    return Column(mainAxisSize: MainAxisSize.max, children: [
      Container(
          padding: const EdgeInsets.only(right: 10),
          height: 25,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                  width: 80,
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    "Set",
                    textScaler: TextScaler.linear(1.1),
                    style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.right,
                  )),
              SizedBox(
                  width: 70,
                  child: Text(
                    "Weight(${_userProvider.userdata?.weight_unit ?? ""})",
                    textScaler: TextScaler.linear(1.1),
                    style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  )),
              Container(width: 35),
              SizedBox(
                  width: 40,
                  child: Text(
                    "Reps",
                    textScaler: TextScaler.linear(1.1),
                    style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  )),
              SizedBox(
                  width: 70,
                  child: Text(
                    "1RM",
                    textScaler: TextScaler.linear(1.1),
                    style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  )),
            ],
          )),
      Expanded(
          child: Column(
        children: [
          Flexible(
            child: ListView.separated(
                shrinkWrap: true,
                itemBuilder: (BuildContext _, int index) {
                  weightController.add(TextEditingController());
                  repsController.add(TextEditingController());
                  return Container(
                      padding: const EdgeInsets.only(right: 10),
                      child: Slidable(
                        endActionPane: ActionPane(
                            extentRatio: 0.2,
                            motion: const ScrollMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (_) {
                                  _editDraft(() {
                                    _draft.sets.removeAt(index);
                                  });
                                  weightController.clear();
                                  repsController.clear();
                                },
                                backgroundColor: const Color(0xFFFE4A49),
                                foregroundColor:
                                    Theme.of(context).primaryColorLight,
                                icon: Icons.delete,
                                label: 'Delete',
                              )
                            ]),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 80,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Transform.scale(
                                      scale: 1.2,
                                      child: Checkbox(
                                          checkColor:
                                              Theme.of(context).highlightColor,
                                          activeColor:
                                              Theme.of(context).primaryColor,
                                          value: _draft.sets[index].ischecked,
                                          onChanged: (newvalue) {
                                            _editDraft(() {
                                              _draft.sets[index]
                                                  .ischecked = newvalue;
                                            });
                                          })),
                                  SizedBox(
                                    width: 25,
                                    child: Text(
                                      "${index + 1}",
                                      textScaler: TextScaler.linear(1.7),
                                      style: TextStyle(
                                        color:
                                            Theme.of(context).primaryColorLight,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 70,
                              child: TextField(
                                controller: weightController[index],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        signed: false, decimal: true),
                                style: TextStyle(
                                  fontSize:
                                      21 * _themeProvider.userFontSize / 0.8,
                                  color: Theme.of(context).primaryColorLight,
                                ),
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText:
                                      "${_draft.sets[index].weight}",
                                  hintStyle: TextStyle(
                                    fontSize:
                                        21 * _themeProvider.userFontSize / 0.8,
                                    color: Theme.of(context).primaryColorLight,
                                  ),
                                ),
                                onChanged: (text) {
                                  double changeweight;
                                  if (text == "") {
                                    changeweight = 0.0;
                                  } else {
                                    changeweight = double.parse(text);
                                  }
                                  _editDraft(() {
                                    _draft.sets[index].weight =
                                        changeweight;
                                  });
                                },
                              ),
                            ),
                            SizedBox(
                                width: 35,
                                child: SvgPicture.asset(
                                    "assets/svg/multiply.svg",
                                    colorFilter: ColorFilter.mode(Theme.of(context).primaryColorLight, BlendMode.srcIn),
                                    height: 19 *
                                        _themeProvider.userFontSize /
                                        0.8)),
                            SizedBox(
                              width: 40,
                              child: TextField(
                                controller: repsController[index],
                                keyboardType: TextInputType.number,
                                style: TextStyle(
                                  fontSize:
                                      21 * _themeProvider.userFontSize / 0.8,
                                  color: Theme.of(context).primaryColorLight,
                                ),
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText:
                                      "${_draft.sets[index].reps}",
                                  hintStyle: TextStyle(
                                    fontSize:
                                        21 * _themeProvider.userFontSize / 0.8,
                                    color: Theme.of(context).primaryColorLight,
                                  ),
                                ),
                                onChanged: (text) {
                                  int changereps;
                                  if (text == "") {
                                    changereps = 1;
                                  } else {
                                    changereps = int.parse(text);
                                  }
                                  _editDraft(() {
                                    _draft.sets[index].reps =
                                        changereps;
                                  });
                                },
                              ),
                            ),
                            SizedBox(
                                width: 70,
                                child: (_draft.sets[index].reps != 1)
                                    ? Text(
                                        (_draft.sets[index].weight * (1 + _draft.sets[index].reps / 30)).toStringAsFixed(1),
                                        textScaler: TextScaler.linear(1.7),
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .primaryColorLight),
                                        textAlign: TextAlign.center,
                                      )
                                    : Text(
                                        "${_draft.sets[index].weight}",
                                        textScaler: TextScaler.linear(1.7),
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .primaryColorLight),
                                        textAlign: TextAlign.center,
                                      )),
                          ],
                        ),
                      ));
                },
                separatorBuilder: (BuildContext _, int index) {
                  return Container(
                    alignment: Alignment.center,
                    height: 0.5,
                    child: Container(
                      alignment: Alignment.center,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      height: 0.5,
                      color: Theme.of(context).primaryColorDark,
                    ),
                  );
                },
                itemCount: _draft.sets.length),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                  onPressed: () {
                    _editDraft(() {
                      _draft.sets.removeLast();
                    });
                  },
                  icon: Icon(
                    Icons.remove,
                    color: Theme.of(context).primaryColorLight,
                    size: 24,
                  )),
              IconButton(
                  onPressed: () {
                    _editDraft(() {
                      _draft.sets.add(wod.Sets(
                          index: 0, weight: 0.0, reps: 1, ischecked: true));
                    });
                  },
                  icon: Icon(
                    Icons.add,
                    color: Theme.of(context).primaryColorLight,
                    size: 24,
                  )),
            ],
          ),
        ],
      ))
    ]);
  }

  Widget _cardioExerciseDetailBodyWidget() {
    return Column(mainAxisSize: MainAxisSize.max, children: [
      Container(
          padding: const EdgeInsets.only(right: 10),
          height: 25,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                  width: 85,
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    "Set",
                    textScaler: TextScaler.linear(1.1),
                    style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.right,
                  )),
              SizedBox(
                  width: 80,
                  child: Text(
                    "거리(Km)",
                    textScaler: TextScaler.linear(1.1),
                    style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  )),
              SizedBox(
                  width: 140,
                  child: Text(
                    "시간(시:분:초)",
                    textScaler: TextScaler.linear(1.1),
                    style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  )),
            ],
          )),
      Expanded(
          child: Column(
        children: [
          Flexible(
            child: ListView.separated(
                shrinkWrap: true,
                itemBuilder: (BuildContext _, int index) {
                  weightController.add(TextEditingController());
                  repsController.add(TextEditingController());
                  Duration time =
                      Duration(seconds: _draft.sets[index].reps);
                  return Container(
                      padding: const EdgeInsets.only(right: 10),
                      child: Slidable(
                        endActionPane: ActionPane(
                            extentRatio: 0.2,
                            motion: const ScrollMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (_) {
                                  _editDraft(() {
                                    _draft.sets.removeAt(index);
                                  });
                                  weightController.clear();
                                  repsController.clear();
                                },
                                backgroundColor: const Color(0xFFFE4A49),
                                foregroundColor: Theme.of(context).cardColor,
                                icon: Icons.delete,
                                label: 'Delete',
                              )
                            ]),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 80,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Transform.scale(
                                      scale: 1.1,
                                      child: Checkbox(
                                          checkColor:
                                              Theme.of(context).highlightColor,
                                          activeColor:
                                              Theme.of(context).primaryColor,
                                          value: _draft.sets[index].ischecked,
                                          onChanged: (newvalue) {
                                            _editDraft(() {
                                              _draft.sets[index]
                                                  .ischecked = newvalue;
                                            });
                                          })),
                                  SizedBox(
                                    width: 25,
                                    child: Text(
                                      "${index + 1}",
                                      textScaler: TextScaler.linear(1.7),
                                      style: TextStyle(
                                        color:
                                            Theme.of(context).primaryColorLight,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: weightController[index],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        signed: false, decimal: true),
                                style: TextStyle(
                                  fontSize:
                                      21 * _themeProvider.userFontSize / 0.8,
                                  color: Theme.of(context).primaryColorLight,
                                ),
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText:
                                      "${_draft.sets[index].weight}",
                                  hintStyle: TextStyle(
                                    fontSize:
                                        21 * _themeProvider.userFontSize / 0.8,
                                    color: Theme.of(context).primaryColorLight,
                                  ),
                                ),
                                onChanged: (text) {
                                  double changeweight;
                                  if (text == "") {
                                    changeweight = 0.0;
                                  } else {
                                    changeweight = double.parse(text);
                                  }
                                  _editDraft(() {
                                    _draft.sets[index].weight =
                                        changeweight;
                                  });
                                },
                              ),
                            ),
                            SizedBox(
                              width: 140,
                              child: Center(
                                child: InkWell(
                                  onTap: () {
                                    final draft = _draft;
                                    final set = draft.sets[index];
                                    showCupertinoModalPopup<void>(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return _buildContainer(
                                              _timerPicker(time, draft, set));
                                        });
                                  },
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.only(
                                            top: 8, bottom: 8),
                                        child: Text(
                                          "${time.inHours.toString().length == 1 ? "0${time.inHours}" : time.inHours}:${time.inMinutes.remainder(60).toString().length == 1 ? "0${time.inMinutes.remainder(60)}" : time.inMinutes.remainder(60)}:${time.inSeconds.remainder(60).toString().length == 1 ? "0${time.inSeconds.remainder(60)}" : time.inSeconds.remainder(60)}",
                                          style: TextStyle(
                                            fontSize:
                                                _themeProvider.userFontSize *
                                                    21 /
                                                    0.8,
                                            color: Theme.of(context)
                                                .primaryColorLight,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ));
                },
                separatorBuilder: (BuildContext _, int index) {
                  return Container(
                    alignment: Alignment.center,
                    height: 0.5,
                    child: Container(
                      alignment: Alignment.center,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      height: 0.5,
                      color: Theme.of(context).primaryColorDark,
                    ),
                  );
                },
                itemCount: _draft.sets.length),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                  onPressed: () {
                    _editDraft(() {
                      _draft.sets.removeLast();
                    });
                  },
                  icon: Icon(
                    Icons.remove,
                    color: Theme.of(context).primaryColorLight,
                    size: 24,
                  )),
              IconButton(
                  onPressed: () {
                    _editDraft(() {
                      _draft.sets.add(wod.Sets(
                          index: 0, weight: 0.0, reps: 1, ischecked: true));
                    });
                  },
                  icon: Icon(
                    Icons.add,
                    color: Theme.of(context).primaryColorLight,
                    size: 24,
                  )),
            ],
          ),
        ],
      ))
    ]);
  }

  Widget _timerPicker(Duration time, hisdata.Exercises draft, wod.Sets set) {
    return CupertinoTimerPicker(
      mode: CupertinoTimerPickerMode.hms,
      minuteInterval: 1,
      secondInterval: 1,
      initialTimerDuration: time,
      onTimerDurationChanged: (Duration changeTimer) {
        if (!mounted || !identical(_draft, draft) || !draft.sets.contains(set)) return;
        initialTimer = changeTimer;
        _editDraft(() {
          set.reps = changeTimer.inSeconds;
        });
      },
    );
  }

  bool _isForeground(ModalRoute<dynamic> route) {
    if (!Visibility.of(context) || !identical(ModalRoute.of(context), route)) return false;
    ModalRoute<dynamic>? current = route;
    while (current != null) {
      if (!current.isCurrent) return false;
      final navigator = current.navigator;
      if (navigator == null) return false;
      current = ModalRoute.of(navigator.context);
    }
    return true;
  }

  Future<void> _editHistoryCheck() async {
    final recorded = _draft.sets.where((set) => set.ischecked as bool && set.weight != 0).toList();
    if (recorded.isEmpty) {
      _deleteExerciseCheck();
      return;
    }

    final users = context.read<UserdataProvider>();
    final provider = context.read<HistorydataProvider>();
    final email = users.userdata?.email;
    final route = ModalRoute.of(context);
    if (route == null || email is! String || email != _draftOwner ||
        !AccountSessions.platform.current(_draftEpoch)) {
      return;
    }
    final feeds = _feeds(provider);
    final feed = _sourceFeed;
    final record = feed != null ? _matchingRecord(feeds[feed]) :
        feeds.map(_matchingRecord).nonNulls.firstOrNull;
    if (record == null) return;
    final presented = record.exercises;
    final index = _selectedIndex(presented);
    if (index < 0) return;
    final selected = presented[index];

    double maximum = 0;
    for (final set in recorded) {
      final value = set.reps == 1 ? set.weight : set.weight * (1 + set.reps / 30);
      if (maximum < value) maximum = value;
    }
    final snapshot = presented.map(copyStatisticsExercise).toList();
    snapshot[index] = copyStatisticsExercise(selected, values: hisdata.Exercises(
        name: selected.name, sets: recorded, onerm: maximum, goal: _draft.goal,
        date: _draft.date, isCardio: _draft.isCardio ?? false));
    final revision = ++_revision;
    final epoch = AccountSessions.platform.epoch;
    final outcome = await submitStatisticsEdit(provider, epoch, HistoryExercisesEdit(
        history_id: record.id, user_email: email, exercises: snapshot));
    if (!mounted || _revision != revision || !AccountSessions.platform.current(epoch) ||
        !identical(context.read<UserdataProvider>(), users) || users.userdata?.email != email ||
        !identical(context.read<HistorydataProvider>(), provider) || !_isForeground(route)) {
      return;
    }
    if (outcome == StatisticsEditResult.applied) {
      showToast("수정 완료");
      route.navigator!.pop();
    } else if (outcome == StatisticsEditResult.rejected) {
      showToast("입력을 확인해주세요");
    }
  }

  void _deleteExerciseCheck() async {
    _hisProvider.deleteExercisedata(widget.history_id, widget.index);
    if (widget.origin_exercises.isNotEmpty) {
      HistoryExercisesEdit(
              history_id: widget.history_id,
              user_email: _userProvider.userdata.email,
              exercises: widget.origin_exercises)
          .patchHistoryExercises()
          .then((data) => data["user_email"] != null
              ? {showToast("수정 완료"), Navigator.of(context).pop()}
              : showToast("입력을 확인해주세요"));
    } else {
      _hisProvider.deleteHistorydata(widget.history_id);
      HistoryDelete(history_id: widget.history_id).deleteHistory().then(
          (data) => data["user_email"] != null
              ? {
                  showToast("수정 완료"),
                  Navigator.of(context).popUntil((route) => route.isFirst)
                }
              : showToast("입력을 확인해주세요"));
    }
  }

  @override
  void dispose() {
    debugPrintSynchronously('dispose');
    super.dispose();
  }

  @override
  void deactivate() {
    debugPrintSynchronously('deactivate');
    super.deactivate();
  }
}
