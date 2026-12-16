import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/repository/history_repository.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/model/exerciseList.dart';
import 'package:sdb_trainer/src/model/historydata.dart';
import 'package:sdb_trainer/src/utils/exercise_util.dart';
import 'package:transition/transition.dart';
import 'package:sdb_trainer/pages/statistics/static_exercise.dart';
import 'package:sdb_trainer/providers/themeMode.dart';
import 'package:sdb_trainer/src/utils/util.dart';

// ignore: must_be_immutable
class FriendHistory extends StatefulWidget {
  SDBdata sdbdata;
  FriendHistory({super.key, required this.sdbdata});

  @override
  FriendHistoryState createState() => _FriendHistoryState._();
}

typedef FriendHistoryState = _FriendHistoryState;

class _FriendHistoryState extends State<FriendHistory>
    with TickerProviderStateMixin {
  _FriendHistoryState._();

  dynamic _userProvider;
  dynamic _themeProvider;
  dynamic _exProvider;
  bool _isEdited = false;
  List<Exercises>? _orderedDraft;
  StatisticsHistoryOrigin? _origin;
  StatisticsHistoryFeed? _sourceFeed;
  int _openedEpoch = AccountSessions.platform.epoch;

  SDBdata? get _liveRecord {
    if (!AccountSessions.platform.current(_openedEpoch)) return null;
    final provider = context.read<HistorydataProvider>();
    final original = widget.sdbdata;
    if (_sourceFeed == null) {
      _origin = StatisticsHistoryOrigin.capture(provider, original.id, original.user_email,
          (row) => identical(row, original));
      // Workout summaries carry a separately decoded response. Ordinary
      // edits can use the existing matching feed; deletion needs provenance.
      _sourceFeed = _origin?.feed ?? StatisticsHistoryFeed.presenting(
          provider, original.id, original.user_email, original.exercises);
    }
    return _sourceFeed?.record(provider, original.id, original.user_email);
  }

  @override
  void didUpdateWidget(FriendHistory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sdbdata.id != widget.sdbdata.id ||
        oldWidget.sdbdata.user_email != widget.sdbdata.user_email) {
      _origin = null;
      _sourceFeed = null;
      _orderedDraft = null;
      _isEdited = false;
      _openedEpoch = AccountSessions.platform.epoch;
    }
  }

  List<Exercises>? get _resolvedOrder {
    final current = _liveRecord?.exercises;
    if (current == null) return null;
    final draft = _orderedDraft;
    if (draft == null || identical(current, draft)) {
      return current;
    }
    if (current.length != draft.length) return null;
    final ordered = <Exercises>[];
    final used = <Exercises>{};
    for (final previous in draft) {
      final item = resolveStatisticsExercise(previous, draft, current);
      if (item == null || !used.add(item)) return null;
      ordered.add(item);
    }
    return ordered;
  }

  List<Exercises> get _presentedExercises => _resolvedOrder ?? _liveRecord?.exercises ?? widget.sdbdata.exercises;

  Future<void> _finishOrder(List<Exercises> presented) async {
    final provider = context.read<HistorydataProvider>();
    final email = context.read<UserdataProvider>().userdata.email as String;
    final epoch = AccountSessions.platform.epoch;
    final users = context.read<UserdataProvider>();
    final snapshot = presented.map(copyStatisticsExercise).toList();
    _orderedDraft = null;
    final result = await submitStatisticsEdit(provider, epoch,
        HistoryExercisesEdit(history_id: widget.sdbdata.id, user_email: email, exercises: snapshot),
        source: _sourceFeed, ownsIntent: () => users.userdata?.email == email &&
            (!mounted || (identical(context.read<HistorydataProvider>(), provider) &&
                identical(context.read<UserdataProvider>(), users))));
    if (result == StatisticsEditResult.rejected && mounted &&
        AccountSessions.platform.current(epoch) && identical(context.read<HistorydataProvider>(), provider) &&
        context.read<UserdataProvider>().userdata?.email == email) {
      showToast("입력을 확인해주세요");
    }
  }

  @override
  void initState() {
    super.initState();
  }

  PreferredSizeWidget _appbarWidget() {
    bool btnDisabled = false;
    return PreferredSize(
        preferredSize: const Size.fromHeight(40.0), // here the desired height
        child: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_outlined),
            color: Theme.of(context).primaryColorLight,
            onPressed: () {
              btnDisabled == true
                  ? null
                  : [
                      btnDisabled = true,
                      Navigator.of(context).pop(),
                    ];
            },
          ),
          title: Text(
            widget.sdbdata.nickname!,
            textScaler: TextScaler.linear(2.0),
            style: TextStyle(color: Theme.of(context).primaryColorLight),
          ),
          actions: [
            widget.sdbdata.user_email == _userProvider.userdata.email
                ? GestureDetector(
                    onTap: () {
                      if (_liveRecord == null ||
                          context.read<UserdataProvider>().userdata?.email != widget.sdbdata.user_email) {
                        return;
                      }
                      setState(() {
                        if (_isEdited == true) {
                          final order = _resolvedOrder;
                          if (order == null) {
                            showToast("운동 기록이 변경되었어요. 순서를 다시 확인해주세요");
                            return;
                          }
                          _finishOrder(order);
                        }
                        _isEdited = !_isEdited;
                      });
                    },
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(
                            right: 12.0, left: 8.0, bottom: 4.0, top: 8.0),
                        child: Text(_isEdited == false ? "수정" : "완료",
                            textScaler: TextScaler.linear(1.8),
                            style: TextStyle(
                                color: Theme.of(context).primaryColor)),
                      ),
                    ),
                  )
                : Container()
          ],
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  Widget _friendHistoryWidget() {
    bool btnDisabled = false;
    return GestureDetector(
      onPanUpdate: (details) {
        if (details.delta.dx > 10 && btnDisabled == false) {
          btnDisabled = true;
          Navigator.of(context).pop();
        }
      },
      child: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: SingleChildScrollView(
            child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Consumer<HistorydataProvider>(
                    builder: (builder, provider, child) {
                  return _onechartExercisesWidget(_presentedExercises);
                }))),
      ),
    );
  }

  Widget _onechartExercisesWidget(dynamic exercises) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ReorderableListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (int oldIndex, int newIndex) {
              if (_isEdited) {
                setState(() {

                  final ordered = _presentedExercises;
                  final item = ordered.removeAt(oldIndex);
                  ordered.insert(newIndex, item);
                  _orderedDraft = List.of(ordered);
                });
              }
            },
            onReorderStart: (index) {},
            onReorderEnd: (index) {},
            itemBuilder: (BuildContext _, int index) {
              return Row(key: Key("$index"), children: [
                _isEdited == true
                    ? ReorderableDragStartListener(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                          child: Container(
                            height: 100,
                            width: 24.0,
                            decoration: BoxDecoration(
                                color: Theme.of(context).primaryColorDark,
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(8.0))),
                          ),
                        ),
                      )
                    : Container(),
                Expanded(
                  child: _onechartExerciseWidget(exercises, widget.sdbdata.id,
                      _userProvider.userdata, true, index),
                )
              ]);
            },
            shrinkWrap: true,
            itemCount: exercises.length,
            scrollDirection: Axis.vertical),
        /*
        _isEdited
            ? GestureDetector(
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      height: 80,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15.0)),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Theme.of(context).primaryColor),
                                child: Icon(
                                  Icons.add,
                                  size: 28.0,
                                  color: Theme.of(context).buttonColor,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 4.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("이곳을 눌러보세요",
                                        textScaleFactor: 1.5,
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .primaryColorLight,
                                        )),
                                    Text("운동을 추가 할 수 있어요",
                                        textScaleFactor: 1.1,
                                        style: TextStyle(
                                          color: Colors.grey,
                                        )),
                                  ],
                                ),
                              )
                            ]),
                      ),
                    ),
                  ),
                ))
            : Container()
            
            운동추가*/
      ],
    );
  }

  Widget _onechartExerciseWidget(
      dynamic exuniq, dynamic historyId, dynamic userdata, bool shirink, index) {
    dynamic exImage;
    final exerciseIndex = _exProvider.exercisesdata.exercises
        .indexWhere((element) => element.name == exuniq[index].name);
    try {
      exImage = extra_completely_new_Ex[extra_completely_new_Ex
              .indexWhere((element) => element.name == exuniq[index].name)]
          .image;
      exImage ??= "";
    } catch (e) {
      exImage = "";
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (widget.sdbdata.user_email ==
                        _userProvider.userdata.email) {
                      ExerciseGuideBottomModal()
                          .exguide(exerciseIndex, context);
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      exImage != ""
                          ? Image.asset(
                              exImage,
                              height: 48,
                              width: 48,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              height: 48,
                              width: 48,
                              decoration:
                                  const BoxDecoration(shape: BoxShape.circle),
                              child: Icon(Icons.image_not_supported,
                                  color: Theme.of(context).primaryColorDark),
                            ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(exuniq[index].name,
                            textScaler: TextScaler.linear(1.4),
                            style: TextStyle(
                                color: Theme.of(context).primaryColorLight)),
                      ),
                    ],
                  ),
                ),
              ),
              widget.sdbdata.user_email == userdata.email
                  ? _isEdited
                      ? GestureDetector(
                          onTap: () {
                            final row = _liveRecord;
                            if (row == null || context.read<UserdataProvider>().userdata?.email != row.user_email) {
                              return;
                            }
                            final visible = _presentedExercises;
                            final selected = resolveStatisticsExercise(exuniq[index], exuniq, visible);
                            if (selected == null) return;
                            // Bind the editor to the current presentation, including a pending reorder.
                            row.exercises = visible;
                            Navigator.push(
                                context,
                                Transition(
                                    child: StaticsExerciseDetails(
                                        exercise: selected,
                                        presentingFeed: _sourceFeed,
                                        historyOrigin: _origin,
                                        index: visible.indexOf(selected),
                                        origin_exercises: visible,
                                        history_id: historyId),
                                    transitionEffect:
                                        TransitionEffect.RIGHT_TO_LEFT));
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.settings,
                              color: Theme.of(context).primaryColorDark,
                            ),
                          ))
                      : Container()
                  : Container()
            ],
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(15.0),
                      bottomRight: Radius.circular(15.0),
                      topLeft: Radius.circular(15.0),
                      bottomLeft: Radius.circular(15.0))),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  exuniq[index].isCardio!
                      ? _cardioExerciseSetsWidget(exuniq[index].sets)
                      : _chartExerciseSetsWidget(exuniq[index].sets,
                          exuniq[index].onerm, exuniq[index].goal, userdata),
                  const SizedBox(height: 4.0)
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _chartExerciseSetsWidget(dynamic sets, dynamic onerm, dynamic goal, dynamic userdata) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            padding: const EdgeInsets.all(5.0),
            height: 28,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(
                  width: 80,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 25,
                        child: Text(
                          "Set",
                          textScaler: TextScaler.linear(1.0),
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                    width: 70,
                    child: Text(
                      "Weight(${_userProvider.userdata.weight_unit})",
                      textScaler: TextScaler.linear(1.0),
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    )),
                Container(width: 35),
                const SizedBox(
                    width: 40,
                    child: Text(
                      "Reps",
                      textScaler: TextScaler.linear(1.0),
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    )),
                const SizedBox(
                    width: 70,
                    child: Text(
                      "1RM",
                      textScaler: TextScaler.linear(1.0),
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    )),
              ],
            )),
        SizedBox(
          child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: Padding(
                  padding: EdgeInsets.zero,
                  child: ListView.separated(
                      itemBuilder: (BuildContext _, int index) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4.0, vertical: 2.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 80,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: 25,
                                      child: Text(
                                        "${index + 1}",
                                        textScaler: TextScaler.linear(1.7),
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .primaryColorLight,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 70,
                                child: Text(
                                  sets[index].weight.toStringAsFixed(1),
                                  textScaler: TextScaler.linear(1.7),
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColorLight,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              SizedBox(
                                  width: 35,
                                  child: SvgPicture.asset(
                                      "assets/svg/multiply.svg",
                                      colorFilter: ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                      height: 14 *
                                          _themeProvider.userFontSize /
                                          0.8)),
                              SizedBox(
                                width: 40,
                                child: Text(
                                  sets[index].reps.toString(),
                                  textScaler: TextScaler.linear(1.7),
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColorLight,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              SizedBox(
                                  width: 70,
                                  child: (sets[index].reps != 1)
                                      ? Text(
                                          "${(sets[index].weight * (1 + sets[index].reps / 30)).toStringAsFixed(1)}",
                                          textScaler: TextScaler.linear(1.7),
                                          style: TextStyle(
                                              color: Theme.of(context)
                                                  .primaryColorLight),
                                          textAlign: TextAlign.center,
                                        )
                                      : Text(
                                          "${sets[index].weight}",
                                          textScaler: TextScaler.linear(1.7),
                                          style: TextStyle(
                                              color: Theme.of(context)
                                                  .primaryColorLight),
                                          textAlign: TextAlign.center,
                                        )),
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (BuildContext _, int index) {
                        return Container(
                          alignment: Alignment.center,
                          height: 0,
                          child: Container(
                            alignment: Alignment.center,
                            height: 0,
                            color: const Color(0xFF717171),
                          ),
                        );
                      },
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: sets.length))),
        ),
        const SizedBox(height: 8),
        Row(
          //mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            const Text("",
                textScaler: TextScaler.linear(1.0),
                style: TextStyle(color: Color(0xFF717171))),
            const Expanded(child: SizedBox()),
            Text(
                "1RM: ${onerm.toStringAsFixed(1) as String}/${goal.toStringAsFixed(1)}${userdata.weight_unit}",
                textScaler: TextScaler.linear(1.2),
                style: const TextStyle(color: Color(0xFF717171)))
          ],
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _cardioExerciseSetsWidget(dynamic sets) {
    double totalDistance = 0;
    num totalTime = 0;
    sets.forEach((value) {
      totalDistance += value.weight;
      totalTime += value.reps;
    });
    return Column(
      children: [
        Container(
            padding: const EdgeInsets.all(5.0),
            height: 28,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(
                  width: 80,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 25,
                        child: Text(
                          "Set",
                          textScaler: TextScaler.linear(1.0),
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      SizedBox(
                          width: MediaQuery.of(context).size.width / 4,
                          child: const Text(
                            "거리(km)",
                            textScaler: TextScaler.linear(1.0),
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          )),
                      SizedBox(
                          width: MediaQuery.of(context).size.width / 4,
                          child: const Text(
                            "운동 시간(시:분:초)",
                            textScaler: TextScaler.linear(1.0),
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ))
                    ],
                  ),
                ),
              ],
            )),
        SizedBox(
          child: ListView.separated(
              itemBuilder: (BuildContext _, int index) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4.0, vertical: 2.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 25,
                              child: Text(
                                "${index + 1}",
                                textScaler: TextScaler.linear(1.7),
                                style: TextStyle(
                                  color: Theme.of(context).primaryColorLight,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 4,
                              child: Text(
                                sets[index].weight.toStringAsFixed(1),
                                textScaler: TextScaler.linear(1.7),
                                style: TextStyle(
                                  color: Theme.of(context).primaryColorLight,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 4,
                              child: Text(
                                Duration(seconds: sets[index].reps.toInt())
                                    .toString()
                                    .split('.')[0],
                                textScaler: TextScaler.linear(1.7),
                                style: TextStyle(
                                  color: Theme.of(context).primaryColorLight,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              separatorBuilder: (BuildContext _, int index) {
                return Container(
                  alignment: Alignment.center,
                  height: 0,
                  child: Container(
                    alignment: Alignment.center,
                    height: 0,
                    color: const Color(0xFF717171),
                  ),
                );
              },
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: sets.length),
        ),
        const SizedBox(height: 4),
        Row(
          //mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            const Expanded(child: SizedBox()),
            Text(
                "Total: ${totalDistance}km/${Duration(seconds: totalTime.toInt()).toString().split('.')[0]}",
                textScaler: TextScaler.linear(1.0),
                style: const TextStyle(color: Color(0xFF717171))),
          ],
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    _themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    _exProvider = Provider.of<ExercisesdataProvider>(context, listen: false);
    return Scaffold(
      appBar: _appbarWidget(),
      body: _friendHistoryWidget(),
    );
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
