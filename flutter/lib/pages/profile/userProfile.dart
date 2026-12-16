import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:sdb_trainer/src/utils/util.dart';
import 'package:transition/transition.dart';
import 'package:sdb_trainer/pages/profile/userProfileIntroduce.dart';
import 'package:sdb_trainer/pages/profile/userProfileNickname.dart';
import 'package:sdb_trainer/pages/profile/userProfileBody.dart';
import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  UserProfileState createState() => _UserProfileState._();
}

typedef UserProfileState = _UserProfileState;

class _UserProfileState extends State<UserProfile> {
  _UserProfileState._();

  dynamic _userProvider;
  dynamic _popProvider;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    _popProvider = Provider.of<PopProvider>(context, listen: false);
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
        body: _userProfileWidget(),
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
            textScaler: const TextScaler.linear(2.5),
            style: TextStyle(color: Theme.of(context).primaryColorLight),
          ),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  void _displayUserDeleteAlert() {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            backgroundColor: Theme.of(context).cardColor,
            title: Text('정말 탈퇴 하시나요?',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 24.0,
                    color: Theme.of(context).primaryColorLight)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('더 많은 기능을 준비 중 이에요',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16.0,
                        color: Theme.of(context).primaryColorLight)),
                const Text('데이터를 지우면 복구 할 수 없어요',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14.0, color: Colors.grey)),
              ],
            ),
            actions: <Widget>[
              _deleteConfirmButton(),
            ],
          );
        });
  }

  Widget _deleteConfirmButton() {
    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: TextButton(
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              textStyle: TextStyle(
                color: Theme.of(context).primaryColorLight,
              ),
              disabledForegroundColor: const Color.fromRGBO(246, 58, 64, 20),
              padding: const EdgeInsets.all(12.0),
            ),
            onPressed: () async {
              try {
                final login = context.read<LoginPageProvider>();
                final user = context.read<UserdataProvider>();
                final scope = login.accountScope;
                await UserDelete().deleteUser(() {
                  if (login.accountScope != scope) return;
                  user.clearAccount();
                  login.closeAccount();
                });
              } catch (_) {
                if (mounted) showToast('탈퇴를 완료할 수 없습니다.');
              }
            },
            child: Text("탈퇴",
                textScaler: TextScaler.linear(1.7),
                style: TextStyle(color: Theme.of(context).primaryColorLight))));
  }

  Widget _userProfileWidget() {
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
            GestureDetector(
              onTap: () {
                _popProvider.profilestackup();
                Navigator.push(
                    context,
                    Transition(
                        child: ProfileNickname(),
                        transitionEffect: TransitionEffect.RIGHT_TO_LEFT));
              },
              child: Consumer<UserdataProvider>(
                  builder: (builder, rpovider, child) {
                return Container(
                    width: MediaQuery.of(context).size.width,
                    height: 50,
                    color: Theme.of(context).cardColor,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 12.0),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_userProvider.userdata.nickname,
                                textScaler: TextScaler.linear(1.1),
                                style: TextStyle(
                                    color:
                                        Theme.of(context).primaryColorLight)),
                            Icon(Icons.chevron_right,
                                color: Theme.of(context).primaryColorDark),
                          ]),
                    ));
              }),
            ),
            GestureDetector(
                onTap: () {
                  _popProvider.profilestackup();
                  Navigator.push(
                      context,
                      Transition(
                          child: ProfileIntroduce(),
                          transitionEffect: TransitionEffect.RIGHT_TO_LEFT));
                },
                child: Container(
                    width: MediaQuery.of(context).size.width,
                    height: 50,
                    color: Theme.of(context).cardColor,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 12.0),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("소개글 변경하기",
                                textScaler: TextScaler.linear(1.1),
                                style: TextStyle(
                                    color:
                                        Theme.of(context).primaryColorLight)),
                            Icon(Icons.chevron_right,
                                color: Theme.of(context).primaryColorDark),
                          ]),
                    ))),
            GestureDetector(onTap: () {
              _popProvider.profilestackup();
              Navigator.push(
                  context,
                  Transition(
                      child: ProfileBody(),
                      transitionEffect: TransitionEffect.RIGHT_TO_LEFT));
            }, child:
                Consumer<UserdataProvider>(builder: (builder, rpovider, child) {
              return Container(
                  width: MediaQuery.of(context).size.width,
                  height: 50,
                  color: Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 12.0),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              "${_userProvider.userdata.height}${_userProvider.userdata.height_unit as String}/"
                              "${_userProvider.userdata.bodyStats.last.weight}${_userProvider.userdata.weight_unit as String}",
                              textScaler: TextScaler.linear(1.1),
                              style: TextStyle(
                                  color: Theme.of(context).primaryColorLight)),
                          Icon(Icons.chevron_right,
                              color: Theme.of(context).primaryColorDark),
                        ]),
                  ));
            })),
            GestureDetector(
              onTap: () {},
              child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: 50,
                  color: Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 12.0),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_userProvider.userdata.isMan ? "남성" : "여성",
                              textScaler: TextScaler.linear(1.1),
                              style: TextStyle(
                                  color: Theme.of(context).primaryColorLight)),
                          Container(),
                        ]),
                  )),
            ),
            GestureDetector(
              onTap: () {
                _displayUserDeleteAlert();
              },
              child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: 50,
                  color: Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 12.0),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("회원탈퇴",
                              textScaler: TextScaler.linear(1.1),
                              style: TextStyle(color: Colors.grey)),
                          Icon(Icons.chevron_right,
                              color: Theme.of(context).primaryColorDark),
                        ]),
                  )),
            ),
            const SizedBox(height: 30),
            GestureDetector(
                onTap: () {
                  displayPhotoDialog(context);
                },
                child: _userProvider.userdata.image == ""
                    ? const Icon(
                        Icons.account_circle,
                        color: Colors.grey,
                        size: 200.0,
                      )
                    : Consumer<UserdataProvider>(
                        builder: (builder, rpovider, child) {
                        return CachedNetworkImage(
                          imageUrl: _userProvider.userdata.image,
                          imageBuilder: (context, imageProivder) => Container(
                            height: 200,
                            width: 200,
                            decoration: BoxDecoration(
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(50)),
                                image: DecorationImage(
                                  image: imageProivder,
                                  fit: BoxFit.cover,
                                )),
                          ),
                        );
                      })),
            TextButton(
                onPressed: () {
                  displayPhotoDialog(context);
                },
                child: Text("사진 편집",
                    style:
                        TextStyle(color: Theme.of(context).primaryColorLight)))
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
