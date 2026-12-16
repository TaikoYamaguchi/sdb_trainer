import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/src/utils/feedCard.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sdb_trainer/providers/historydata.dart';
import 'package:sdb_trainer/src/utils/imageFullViewer.dart';
import 'package:transition/transition.dart';

// ignore: must_be_immutable
class FriendProfile extends StatefulWidget {
  User user;
  FriendProfile({super.key, required this.user});

  @override
  FriendProfileState createState() => _FriendProfileState._();
}

typedef FriendProfileState = _FriendProfileState;

class _FriendProfileState extends State<FriendProfile> {
  _FriendProfileState._();

  dynamic _userProvider;
  dynamic _hisProvider;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _hisProvider = Provider.of<HistorydataProvider>(context, listen: false);
    _userProvider = Provider.of<UserdataProvider>(context, listen: false);
    return Scaffold(
      appBar: _appbarWidget(),
      body: _userProfileWidget(),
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
          title:
              Consumer<UserdataProvider>(builder: (builder, provider, child) {
            return Text(
              widget.user.nickname,
              textScaler: TextScaler.linear(1.7),
              style: TextStyle(color: Theme.of(context).primaryColorLight),
            );
          }),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  Widget _userProfileWidget() {
    bool btnDisabled = false;
    _hisProvider.getUserEmailHistorydata(widget.user.email);
    return GestureDetector(
        onPanUpdate: (details) {
          if (details.delta.dx > 10 && btnDisabled == false) {
            btnDisabled = true;
            Navigator.of(context).pop();
            debugPrintSynchronously("Dragging in +X direction");
          }
        },
        child: SingleChildScrollView(
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            child:
                Consumer<UserdataProvider>(builder: (builder, provider, child) {
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    FullScreenImageViewer(widget.user.image)),
                          );
                        },
                        child: widget.user.image == ""
                            ? const Icon(
                                Icons.account_circle,
                                color: Colors.grey,
                                size: 160.0,
                              )
                            : CachedNetworkImage(
                                imageUrl: widget.user.image,
                                imageBuilder: (context, imageProivder) =>
                                    Container(
                                  height: 160.0,
                                  width: 160.0,
                                  decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(50)),
                                      image: DecorationImage(
                                        image: imageProivder,
                                        fit: BoxFit.cover,
                                      )),
                                ),
                              )),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(widget.user.selfIntroduce,
                            textAlign: TextAlign.left,
                            textScaler: TextScaler.linear(1.3),
                            style: TextStyle(
                                color: Theme.of(context).primaryColorLight)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                          onTap: () {
                            widget.user.liked.isNotEmpty
                                ? _showLikeFreindBottomSheet(widget.user.liked)
                                : null;
                          },
                          child: SizedBox(
                            width: 70,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  widget.user.liked.length.toString(),
                                  textScaler: TextScaler.linear(2.0),
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                Text("팔로워",
                                    textScaler: TextScaler.linear(1.3),
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .primaryColorLight))
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            widget.user.like.isNotEmpty
                                ? _showLikeFreindBottomSheet(widget.user.like)
                                : null;
                          },
                          child: SizedBox(
                            width: 70,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  widget.user.like.length.toString(),
                                  textScaler: TextScaler.linear(2.0),
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                Text("팔로잉",
                                    textScaler: TextScaler.linear(1.3),
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .primaryColorLight))
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                widget.user.history_cnt.toString(),
                                textScaler: TextScaler.linear(2.0),
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              Text("운동기록",
                                  textScaler: TextScaler.linear(1.3),
                                  style: TextStyle(
                                      color:
                                          Theme.of(context).primaryColorLight))
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 24),
                    _feedLikeButton(provider, widget.user),
                    _feedCardList(context),
                  ]);
            }),
          ),
        ));
  }

  Widget _feedLikeButton(dynamic provider, dynamic user) {
    bool isLiked = onIsLikedCheck(provider, user);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: TextButton(
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: 40.0,
          decoration: BoxDecoration(
              color: isLiked ? Theme.of(context).primaryColor : Colors.grey,
              borderRadius: BorderRadius.circular(10)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                  provider.userdata.email == user.email
                      ? "본 계정입니다"
                      : isLiked
                          ? "팔로잉 중 "
                          : "팔로우 하기 ",
                  textScaler: TextScaler.linear(1.3),
                  style: TextStyle(color: Theme.of(context).highlightColor)),
            ],
          ),
        ),
        onPressed: () {
          if (provider.userdata.email != user.email) {
            onLikeButtonTapped(isLiked, user);
          }
        },
      ),
    );
  }

  void _showLikeFreindBottomSheet(List<dynamic> users) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Container(
              padding: const EdgeInsets.all(12.0),
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                color: Theme.of(context).cardColor,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: Container(
                      height: 6.0,
                      width: 80.0,
                      decoration: BoxDecoration(
                          color: Theme.of(context).primaryColorDark,
                          borderRadius:
                              const BorderRadius.all(Radius.circular(8.0))),
                    ),
                  ),
                  Expanded(
                      child: SingleChildScrollView(
                          child: ListView.separated(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemBuilder: (BuildContext _, int index) {
                                var userLikesEmail = _userProvider
                                    .userFriendsAll.userdatas
                                    .where((user) => user.email == users[index])
                                    .toList()[0];
                                return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 5),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                  context,
                                                  Transition(
                                                      child: FriendProfile(
                                                          user: userLikesEmail),
                                                      transitionEffect:
                                                          TransitionEffect
                                                              .RIGHT_TO_LEFT));
                                            },
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                userLikesEmail.image == ""
                                                    ? const Icon(
                                                        Icons.account_circle,
                                                        color: Colors.grey,
                                                        size: 46.0,
                                                      )
                                                    : CachedNetworkImage(
                                                        imageUrl: userLikesEmail
                                                            .image,
                                                        imageBuilder: (context,
                                                                imageProivder) =>
                                                            Container(
                                                          height: 46,
                                                          width: 46,
                                                          decoration:
                                                              BoxDecoration(
                                                                  borderRadius: const BorderRadius
                                                                          .all(
                                                                      Radius.circular(
                                                                          50)),
                                                                  image:
                                                                      DecorationImage(
                                                                    image:
                                                                        imageProivder,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  )),
                                                        ),
                                                      ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 5.0),
                                                  child: Text(
                                                    userLikesEmail.nickname,
                                                    textScaler: TextScaler.linear(1.5),
                                                    style: TextStyle(
                                                        color: Theme.of(context)
                                                            .primaryColorLight),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        ]));
                              },
                              separatorBuilder:
                                  (BuildContext _, int index) {
                                return Container(
                                  alignment: Alignment.center,
                                  height: 0.3,
                                  child: Container(
                                    alignment: Alignment.center,
                                    height: 0.3,
                                    color: Theme.of(context).primaryColorDark,
                                  ),
                                );
                              },
                              itemCount: users.length))),
                ],
              )),
        );
      },
    );
  }

  bool onIsLikedCheck(dynamic provider, dynamic user) {
    if (provider.userdata.like.contains(user.email)) {
      return true;
    } else {
      return false;
    }
  }

  bool onLikeButtonTapped(bool isLiked, user) {
    if (isLiked == true) {
      UserLike(
              liked_email: user.email,
              user_email: _userProvider.userdata.email,
              status: "remove",
              disorlike: "like")
          .patchUserLike();
      _userProvider.patchUserLikedata(user, "remove");
      return false;
    } else {
      UserLike(
              liked_email: user.email,
              user_email: _userProvider.userdata.email,
              status: "append",
              disorlike: "like")
          .patchUserLike();
      _userProvider.patchUserLikedata(user, "append");
      return !isLiked;
    }
  }
}

Widget _feedCardList(dynamic context) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Consumer<HistorydataProvider>(builder: (builder, provider, child) {
        try {
          return provider.historydataUserEmail.sdbdatas.isEmpty != true
              ? ListView.separated(
                  itemBuilder: (BuildContext _, int index) {
                    if (index < provider.historydataUserEmail.sdbdatas.length) {
                      return Center(
                          child: provider.historydataUserEmail.sdbdatas[index]
                                  .isVisible
                              ? FeedCard(
                                  sdbdata: provider
                                      .historydataUserEmail.sdbdatas[index],
                                  index: index,
                                  feedListCtrl: 0,
                                  ad: false,
                                  openUserDetail: false)
                              : Container());
                    } else {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                            child: Text("운동을 시작해보고 있어요",
                                style: TextStyle(
                                    color:
                                        Theme.of(context).primaryColorLight))),
                      );
                    }
                  },
                  physics: const NeverScrollableScrollPhysics(),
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
                  shrinkWrap: true,
                  itemCount: provider.historydataUserEmail.sdbdatas.length + 1)
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                      child: Text("운동을 시작해보고 있어요",
                          style: TextStyle(
                              color: Theme.of(context).primaryColorLight))),
                );
        } catch (e) {
          return const CircularProgressIndicator();
        }
      }),
    ],
  );
}
