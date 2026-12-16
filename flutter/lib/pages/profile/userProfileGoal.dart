import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:sdb_trainer/providers/exercisesdata.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/repository/exercises_repository.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/utils/util.dart';

class ProfileGoal extends StatefulWidget {
  const ProfileGoal({super.key});

  @override
  ProfileGoalState createState() => _ProfileGoalState._();
}

typedef ProfileGoalState = _ProfileGoalState;

class _ProfileGoalState extends State<ProfileGoal> {
  _ProfileGoalState._();

  bool isLoading = false;
  dynamic _userProvider;
  dynamic _exProvider;
  dynamic _exerciseList;

  final List<TextEditingController> _onermController = [];
  final List<TextEditingController> _goalController = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    _exProvider = Provider.of<ExercisesdataProvider>(context, listen: false);
    _exerciseList = _exProvider.exercisesdata.exercises;

    return Consumer<PopProvider>(builder: (_, provider, child) {
      bool canPop = provider.isprostacking;
      canPop == false
          ? null
          : [
              provider.profilestackdown(),
              provider.propopoff(),
              Future.delayed(Duration.zero, () async {
                if (!context.mounted) return;
                Navigator.of(context).pop();
              })
            ];
      return Scaffold(appBar: _appbarWidget(), body: _signupExerciseWidget());
    });
  }

  PreferredSizeWidget _appbarWidget() {
    var btnDisabled = false;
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
                      Navigator.of(context).pop(),
                      btnDisabled = true,
                    ];
            },
          ),
          title: Text(
            "",
            textScaler: TextScaler.linear(2.5),
            style: TextStyle(color: Theme.of(context).primaryColorLight),
          ),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  Widget _signupExerciseWidget() {
    bool btnDisabled = false;
    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        onPanUpdate: (details) {
          if (details.delta.dx > 10 && btnDisabled == false) {
            btnDisabled = true;
            Navigator.of(context).pop();
            debugPrintSynchronously("Dragging in +X direction");
          }
        },
        child: Center(
            child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Expanded(
                        flex: 1,
                        child: SizedBox(),
                      ),
                      Text("운동 정보 수정",
                          textScaler: TextScaler.linear(2.7),
                          style: TextStyle(
                              color: Theme.of(context).primaryColorLight,
                              fontWeight: FontWeight.w600)),
                      Text("목표치와 1rm을 설정해보세요",
                          textScaler: TextScaler.linear(1.3),
                          style: TextStyle(
                              color: Theme.of(context).primaryColorLight)),
                      const SizedBox(
                        height: 40,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                                width: 120,
                                child: Text(
                                  "운동",
                                  textScaler: TextScaler.linear(1.5),
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColorLight,
                                  ),
                                )),
                            SizedBox(
                                width: 70,
                                child: Text("1rm",
                                    textScaler: TextScaler.linear(1.5),
                                    style: TextStyle(
                                      color:
                                          Theme.of(context).primaryColorLight,
                                    ),
                                    textAlign: TextAlign.center)),
                            SizedBox(
                                width: 80,
                                child: Text("목표",
                                    textScaler: TextScaler.linear(1.5),
                                    style: TextStyle(
                                      color:
                                          Theme.of(context).primaryColorLight,
                                    ),
                                    textAlign: TextAlign.center))
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 10,
                        child: ListView.separated(
                            itemBuilder: (BuildContext _, int index) {
                              return Center(
                                  child: _exerciseWidget(
                                      _exerciseList[index], index));
                            },
                            separatorBuilder:
                                (BuildContext _, int index) {
                              return Container(
                                alignment: Alignment.center,
                                height: 0.5,
                                child: Container(
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  height: 0.5,
                                  color: Theme.of(context).primaryColorDark,
                                ),
                              );
                            },
                            itemCount: _exerciseList.length),
                      ),
                      const Expanded(
                        flex: 2,
                        child: SizedBox(),
                      ),
                      _weightSubmitButton(context),
                    ]))));
  }

  Widget _exerciseWidget(dynamic exercises, dynamic index) {
    _onermController
        .add(TextEditingController(text: exercises.onerm.toStringAsFixed(1)));
    _goalController
        .add(TextEditingController(text: exercises.goal.toStringAsFixed(1)));
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                exercises.name,
                textScaler: TextScaler.linear(1.5),
                style: TextStyle(color: Theme.of(context).primaryColorLight),
              ),
            ),
            SizedBox(
              width: 70,
              child: TextFormField(
                  controller: _onermController[index],
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: false, decimal: true),
                  style: TextStyle(
                      fontSize: 18, color: Theme.of(context).primaryColorLight),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: exercises.onerm.toStringAsFixed(1),
                      hintStyle: TextStyle(
                          fontSize: 18,
                          color: Theme.of(context).primaryColorLight)),
                  onChanged: (text) {
                    double changeweight;
                    if (text == "") {
                      changeweight = 0.0;
                    } else {
                      changeweight = double.parse(text);
                    }
                    setState(() {
                      _exerciseList[index].onerm = changeweight;
                    });
                  }),
            ),
            SizedBox(
              width: 80,
              child: TextFormField(
                  controller: _goalController[index],
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: false, decimal: true),
                  style: TextStyle(
                      fontSize: 18, color: Theme.of(context).primaryColorLight),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: exercises.goal.toStringAsFixed(1),
                      hintStyle: TextStyle(
                          fontSize: 18,
                          color: Theme.of(context).primaryColorLight)),
                  onChanged: (text) {
                    double changeweight;
                    if (text == "") {
                      changeweight = 0.0;
                    } else {
                      changeweight = double.parse(text);
                    }
                    setState(() {
                      _exerciseList[index].goal = changeweight;
                    });
                  }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weightSubmitButton(dynamic context) {
    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: TextButton(
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              foregroundColor: Theme.of(context).primaryColor,
              backgroundColor: Theme.of(context).primaryColor,
              textStyle: TextStyle(
                color: Theme.of(context).primaryColorLight,
              ),
              padding: const EdgeInsets.all(8.0),
            ),
            onPressed: () => _postExerciseCheck(),
            child: Text(isLoading ? 'loggin in.....' : "운동 정보 수정",
                textScaler: TextScaler.linear(1.5),
                style: TextStyle(color: Theme.of(context).highlightColor))));
  }

  void _postExerciseCheck() async {
    ExerciseEdit(
            user_email: _userProvider.userdata.email, exercises: _exerciseList)
        .editExercise()
        .then((data) => data["user_email"] != null
            ? {
                showToast("수정 완료"),
                _exProvider.getdata(),
                if (mounted) Navigator.pop(context)
              }
            : showToast("입력을 확인해주세요"));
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
