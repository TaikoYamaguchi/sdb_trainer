import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/userpreference.dart';
import 'package:sdb_trainer/src/utils/firebase_fcm.dart';
import 'dart:async';
import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';
import 'package:permission_handler/permission_handler.dart';

class UserNotification extends StatefulWidget {
  const UserNotification({super.key});

  @override
  UserNotificationState createState() => _UserNotificationState._();
}

typedef UserNotificationState = _UserNotificationState;

class _UserNotificationState extends State<UserNotification> {
  _UserNotificationState._();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
      return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: _appbarWidget(),
        body: _userNotificationWidget(),
      );
    });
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

  Widget _userNotificationWidget() {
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
        child: SingleChildScrollView(
          child: Column(children: [
            Consumer<PrefsProvider>(builder: (builder, provider, child) {
              return Container(
                  width: MediaQuery.of(context).size.width,
                  height: 50,
                  color: Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 12.0),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("댓글 알람 받기",
                              textScaler: TextScaler.linear(1.1),
                              style: TextStyle(
                                  color: Theme.of(context).primaryColorLight)),
                          SizedBox(
                            width: 100,
                            child: CustomSlidingSegmentedControl(
                                initialValue: provider.commentNotification!,
                                height: 24.0,
                                children: {
                                  true: Text("on",
                                      style: TextStyle(
                                          color: provider.commentNotification!
                                              ? Theme.of(context).highlightColor
                                              : Theme.of(context)
                                                  .primaryColorLight)),
                                  false: Text("off",
                                      style: TextStyle(
                                          color: provider.commentNotification!
                                              ? Theme.of(context)
                                                  .primaryColorLight
                                              : Theme.of(context)
                                                  .highlightColor))
                                },
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Theme.of(context).indicatorColor),
                                innerPadding: const EdgeInsets.all(4),
                                thumbDecoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Theme.of(context).primaryColor),
                                onValueChanged: (bool value) async {
                                  if (!provider.systemNotification!) {
                                    openAppSettings();
                                  }
                                  try {
                                    await provider.setAlarmPrefs(value);
                                    await fcmSetting();
                                  } catch (_) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('알림 설정을 완료할 수 없습니다.')));
                                    }
                                  }
                                }),
                          )
                        ]),
                  ));
            }),
          ]),
        ));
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
