import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/src/utils/util.dart';
import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';

class ProfileBody extends StatefulWidget {
  const ProfileBody({super.key});

  @override
  ProfileBodyState createState() => _ProfileBodyState._();
}

typedef ProfileBodyState = _ProfileBodyState;

class _ProfileBodyState extends State<ProfileBody> {
  _ProfileBodyState._();

  bool isLoading = false;
  dynamic _userProvider;
  dynamic _userHeightCtrl;
  dynamic _userWeightCtrl;
  final DateTime _toDay = DateTime.now();
  dynamic _heightUnitList;
  dynamic _weightUnitList;
  var _userWeightUnitCtrl = "kg";
  var _userHeightUnitCtrl = "cm";
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    TextEditingController(text: _userProvider.userdata.nickname);

    _userHeightCtrl =
        TextEditingController(text: _userProvider.userdata.height.toString());
    _userWeightCtrl = TextEditingController(
        text: _userProvider.userdata.bodyStats.last.weight.toString());

    _userHeightCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _userHeightCtrl.text.length));

    _userWeightCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _userWeightCtrl.text.length));
    _heightUnitList = <String, Widget>{
      "cm": Text("cm",
          textScaler: TextScaler.linear(2.0),
          style: TextStyle(
              color: _userHeightUnitCtrl == "cm"
                  ? Theme.of(context).highlightColor
                  : Theme.of(context).primaryColorLight)),
      "inch": Text("inch",
          textScaler: TextScaler.linear(2.0),
          style: TextStyle(
              color: _userHeightUnitCtrl == "inch"
                  ? Theme.of(context).highlightColor
                  : Theme.of(context).primaryColorLight)),
    };
    _weightUnitList = <String, Widget>{
      "kg": Text("kg",
          textScaler: TextScaler.linear(2.0),
          style: TextStyle(
              color: _userWeightUnitCtrl == "kg"
                  ? Theme.of(context).highlightColor
                  : Theme.of(context).primaryColorLight)),
      "lb": Text("lb",
          textScaler: TextScaler.linear(2.0),
          style: TextStyle(
              color: _userWeightUnitCtrl == "lb"
                  ? Theme.of(context).highlightColor
                  : Theme.of(context).primaryColorLight)),
    };

    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: _appbarWidget(),
        body: _signupSettingWidget());
  }

  PreferredSizeWidget _appbarWidget() {
    var btnDisabled = false;
    return PreferredSize(
        preferredSize: const Size.fromHeight(40.0), // here the desired height
        child: AppBar(
          elevation: 0.0,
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

  Widget _signupSettingWidget() {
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
        child: Container(
          child: Center(
              child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Expanded(
                          flex: 3,
                          child: SizedBox(),
                        ),
                        Text("키, 몸무게 수정",
                            textScaler: TextScaler.linear(2.7),
                            style: TextStyle(
                                color: Theme.of(context).primaryColorLight,
                                fontWeight: FontWeight.w600)),
                        const Text("체형을 입력 할 수 있어요",
                            textScaler: TextScaler.linear(1.3),
                            style: TextStyle(
                              color: Colors.grey,
                            )),
                        const SizedBox(
                          height: 24,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(child: _heightWidget()),
                            const SizedBox(
                              width: 8,
                            ),
                            Expanded(child: _heightUnitWidget())
                          ],
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(child: _weightWidget()),
                            const SizedBox(
                              width: 8,
                            ),
                            Expanded(child: _weightUnitWidget())
                          ],
                        ),
                        const Expanded(
                          flex: 3,
                          child: SizedBox(),
                        ),
                        _editButton(context)
                      ]))),
        ));
  }

  Widget _heightWidget() {
    return TextFormField(
      readOnly: true,
      autofocus: true,
      controller: _userHeightCtrl,
      keyboardType:
          const TextInputType.numberWithOptions(signed: false, decimal: true),
      style: TextStyle(color: Theme.of(context).primaryColorLight),
      decoration: InputDecoration(
        filled: true,
        labelText: "키",
        labelStyle: const TextStyle(color: Colors.grey),
        focusedBorder: UnderlineInputBorder(
          borderSide:
              BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
              color: Theme.of(context).primaryColorLight, width: 1.0),
        ),
      ),
    );
  }

  Widget _weightWidget() {
    return TextFormField(
      controller: _userWeightCtrl,
      keyboardType:
          const TextInputType.numberWithOptions(signed: false, decimal: true),
      style: TextStyle(color: Theme.of(context).primaryColorLight),
      decoration: InputDecoration(
        filled: true,
        labelText: "몸무게",
        labelStyle: const TextStyle(color: Colors.grey),
        focusedBorder: UnderlineInputBorder(
          borderSide:
              BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
              color: Theme.of(context).primaryColorLight, width: 1.0),
        ),
      ),
    );
  }

  Widget _weightUnitWidget() {
    return CustomSlidingSegmentedControl(
        isStretch: true,
        height: 48.0,
        children: _weightUnitList,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).cardColor,
        ),
        innerPadding: const EdgeInsets.all(4),
        thumbDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).primaryColor),
        onValueChanged: (i) {
          setState(() {
            _userWeightUnitCtrl = i as String;
          });
        });
  }

  Widget _heightUnitWidget() {
    return CustomSlidingSegmentedControl(
        isStretch: true,
        height: 48.0,
        children: _heightUnitList,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).cardColor,
        ),
        innerPadding: const EdgeInsets.all(4),
        thumbDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).primaryColor),
        onValueChanged: (i) {
          setState(() {
            _userHeightUnitCtrl = i as String;
          });
        });
  }

  Widget _editButton(dynamic context) {
    return SizedBox(
        height: 56,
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
            onPressed: () {
              _userProvider.setUserWeightAdd(
                  _toDay.toString(),
                  double.parse(_userWeightCtrl.text),
                  _userProvider.userdata.bodyStats.last.weight);
              showToast("수정 완료");
              Navigator.pop(context);
            },
            child: Text(isLoading ? 'loggin in.....' : "프로필 수정",
                textScaler: TextScaler.linear(1.5),
                style: TextStyle(color: Theme.of(context).highlightColor))));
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
