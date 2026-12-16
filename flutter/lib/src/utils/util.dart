import 'package:dio/dio.dart' show CancelToken;
import 'package:sdb_trainer/src/model/userdata.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';

import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:sdb_trainer/providers/loginState.dart';
import 'package:sdb_trainer/repository/user_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';

const USER_NICK_NAME = "USER_NICK_NAME";
const STATUS_LOGIN = 'STATUS_LOGIN';
const STATUS_LOGOUT = "STATUS_LOGOUT";

void showToast(String message) {
  Fluttertoast.showToast(
      fontSize: 13,
      msg: ' $message',
      backgroundColor: const Color(0xff7a28cb),
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM);
}

Future<bool> userLogOut(BuildContext context) async {
  final login = context.read<LoginPageProvider>();
  final user = context.read<UserdataProvider>();
  final clearing = AccountSessions.platform.revoke();
  user.clearAccount();
  login.closeAccount();
  try {
    await clearing;
    return true;
  } catch (_) {
    showToast('로그아웃을 완료하지 못했습니다. 다시 시도해주세요.');
    return false;
  }
}

Future<void> _getUserImage(ImageSource source, BuildContext context) async {
  final sessions = AccountSessions.platform;
  final epoch = sessions.epoch;
  final user = context.read<UserdataProvider>();
  final route = ModalRoute.of(context);
  try {
    final account = await sessions.active();
    if (!context.mounted || route?.isCurrent != true || !sessions.current(epoch)) return;
    final file = await ImagePicker().pickImage(source: source, imageQuality: 30);
    if (file == null || !context.mounted || route?.isCurrent != true || !sessions.current(epoch)) return;
    final result = await showDialog<User>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ProfileUpload(file: file.path, owner: account, epoch: epoch),
    );
    if (result != null && context.mounted && sessions.current(epoch) && await sessions.stillActive(account)) {
      if (context.mounted && route?.isCurrent == true && sessions.current(epoch)) user.setUserdata(result);
    }
  } catch (_) {
    if (context.mounted && route?.isCurrent == true && sessions.current(epoch)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('사진을 가져올 수 없습니다.')));
    }
  }
}

class _ProfileUpload extends StatefulWidget {
  const _ProfileUpload({required this.file, required this.owner, required this.epoch});
  final String file;
  final SessionSnapshot owner;
  final int epoch;

  @override
  State<_ProfileUpload> createState() => _ProfileUploadState();
}

class _ProfileUploadState extends State<_ProfileUpload> {
  final _cancellation = CancelToken();
  double? _progress;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _send();
  }

  Future<void> _send() async {
    bool current() => mounted && !_cancellation.isCancelled && AccountSessions.platform.current(widget.epoch);
    try {
      final user = await UserImageEdit(file: widget.file, owner: widget.owner, cancellation: _cancellation,
        onProgress: (sent, total) {
          if (current() && total > 0) setState(() => _progress = sent / total);
        }).patchUserImage();
      if (mounted && current() && ModalRoute.of(context)?.isCurrent == true) Navigator.pop(context, user);
    } catch (_) {
      if (current()) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, _) { if (didPop) _cancellation.cancel(); },
    child: AlertDialog(
      content: _failed ? const Text('사진 저장 결과를 확인할 수 없습니다. 프로필을 확인해주세요.') :
          LinearProgressIndicator(value: _progress),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(_failed ? '닫기' : '취소'))],
    ),
  );

  @override
  void dispose() {
    _cancellation.cancel();
    super.dispose();
  }
}

final _photoGestures = Expando<bool>();

Future<void> displayPhotoDialog(BuildContext owner) async {
  if (_photoGestures[owner] == true) return;
  _photoGestures[owner] = true;
  try {
    final source = await showDialog<ImageSource>(
      context: owner,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10.0, 10.0, 10.0, 20.0),
                    child: Text("사진을 어디서 가져올까요?",
                        style: TextStyle(
                            color: Theme.of(context).primaryColorLight,
                            fontSize: 16.0)),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 3 / 4,
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(
                            width: MediaQuery.of(context).size.width / 4,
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
                                disabledForegroundColor:
                                    const Color.fromRGBO(246, 58, 64, 20),
                                padding: const EdgeInsets.all(12.0),
                              ),
                              onPressed: () {
                                Navigator.pop(context, ImageSource.camera);
                              },
                              child: Column(
                                children: [
                                  Icon(Icons.camera_alt,
                                      size: 24,
                                      color: Theme.of(context).highlightColor),
                                  Text('촬영',
                                      style: TextStyle(
                                          fontSize: 16,
                                          color: Theme.of(context)
                                              .highlightColor)),
                                ],
                              ),
                            )),
                        SizedBox(
                            width: MediaQuery.of(context).size.width / 4,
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
                                disabledForegroundColor:
                                    const Color.fromRGBO(246, 58, 64, 20),
                                padding: const EdgeInsets.all(12.0),
                              ),
                              onPressed: () {
                                Navigator.pop(context, ImageSource.gallery);
                              },
                              child: Column(
                                children: [
                                  Icon(Icons.collections,
                                      size: 24,
                                      color: Theme.of(context).highlightColor),
                                  Text('갤러리',
                                      style: TextStyle(
                                          fontSize: 16,
                                          color: Theme.of(context)
                                              .highlightColor)),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      });
    if (source != null && owner.mounted) await _getUserImage(source, owner);
  } finally {
    _photoGestures[owner] = false;
  }
}

void displayErrorAlert(dynamic context, dynamic title, dynamic message) {
  showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          backgroundColor: Theme.of(context).cardColor,
          title: Text(title,
              textAlign: TextAlign.left,
              style: TextStyle(
                  color: Theme.of(context).primaryColorLight, fontSize: 14)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontSize: 14)),
            ],
          ),
          actions: <Widget>[
            _deleteConfirmButton(context),
          ],
        );
      });
}

Widget _deleteConfirmButton(dynamic context) {
  return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: TextButton(
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Theme.of(context).primaryColor,
            textStyle: TextStyle(
              color: Theme.of(context).primaryColorLight,
            ),
            disabledForegroundColor: const Color.fromRGBO(246, 58, 64, 20),
            padding: const EdgeInsets.all(12.0),
          ),
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: Text("확인",
              style: TextStyle(
                  fontSize: 20.0, color: Theme.of(context).highlightColor))));
}

void displayShareAlert(dynamic context, dynamic title, dynamic message) {
  showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          backgroundColor: Theme.of(context).cardColor,
          title: Text(title,
              textAlign: TextAlign.left,
              style: TextStyle(
                  color: Theme.of(context).primaryColorLight, fontSize: 14)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontSize: 14)),
            ],
          ),
          actions: <Widget>[
            const _ShareConfirmButton()
          ],
        );
      });
}

class _ShareConfirmButton extends StatefulWidget {
  const _ShareConfirmButton();
  @override
  State<_ShareConfirmButton> createState() => _ShareConfirmButtonState();
}

class _ShareConfirmButtonState extends State<_ShareConfirmButton> {
  bool sharing = false;
  @override
  Widget build(BuildContext context) {
  return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: TextButton(
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Theme.of(context).primaryColor,
            textStyle: TextStyle(
              color: Theme.of(context).primaryColorLight,
            ),
            disabledForegroundColor: const Color.fromRGBO(246, 58, 64, 20),
            padding: const EdgeInsets.all(12.0),
          ),
          onPressed: () async {
            if (sharing) return;
            final route = ModalRoute.of(context);
            sharing = true;
            try {
            final box = context.findRenderObject() as RenderBox?;

            const appStoreURL =
                "https://apps.apple.com/kr/app/supero/id6444859542";
            const playStoreURL =
                "https://play.google.com/store/apps/details?id=com.tk_lck.supero";
            await SharePlus.instance.share(ShareParams(
                text: "Supero에서 같이 운동해요💪\n\n운동과 기록도 하고 무게도 올리고 공유 할 수 있어요😁\n\n아래 눌러서 설치해요\n\n- PlayStore : $playStoreURL\n\n- AppStore : $appStoreURL",
                sharePositionOrigin:
                    box!.localToGlobal(Offset.zero) & box.size));
            if (context.mounted && route?.isCurrent == true) Navigator.of(context, rootNavigator: true).pop();
            } catch (_) {
              if (context.mounted && route?.isCurrent == true) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('공유할 수 없습니다.')));
              }
            } finally {
              sharing = false;
            }
          },
          child: Text("공유하기",
              style: TextStyle(
                  fontSize: 20.0, color: Theme.of(context).highlightColor))));
}
}

Future<Map<String, dynamic>> getDeviceInfo() async {
  DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
  Map<String, dynamic> deviceData = <String, dynamic>{};

  try {
    if (Platform.isAndroid) {
      deviceData = _readAndroidDeviceInfo(await deviceInfoPlugin.androidInfo);
    } else if (Platform.isIOS) {
      deviceData = _readIosDeviceInfo(await deviceInfoPlugin.iosInfo);
    }
  } catch (error) {
    deviceData = {"Error": "Failed to get platform version."};
  }

  return deviceData;
}

Map<String, dynamic> _readAndroidDeviceInfo(AndroidDeviceInfo info) {
  var release = info.version.release;
  var sdkInt = info.version.sdkInt;
  var manufacturer = info.manufacturer;
  var model = info.model;

  return {
    "OS 버전": "Android $release (SDK $sdkInt)",
    "기기": "$manufacturer $model"
  };
}

Map<String, dynamic> _readIosDeviceInfo(IosDeviceInfo info) {
  var systemName = info.systemName;
  var version = info.systemVersion;
  var machine = info.utsname.machine;

  return {"OS 버전": "$systemName $version", "기기": machine};
}

Future<Map<String, dynamic>> getAppInfo() async {
  PackageInfo info = await PackageInfo.fromPlatform();
  return {"Supero 버전": info.version};
}

Future<bool> requestCameraPermission(BuildContext context) async {
  // 권한 요청
  PermissionStatus status = await Permission.notification.request();
  // 결과 확인
  if (!status.isGranted) {
    if (!context.mounted) return false;
    // 허용이 안된 경우
    showDialog(
        context: context,
        builder: (BuildContext context) {
          // 권한없음을 다이얼로그로 알림
          return AlertDialog(
            content: const Text("권한 설정을 확인해주세요."),
            actions: [
              TextButton(
                  onPressed: () {
                    openAppSettings(); // 앱 설정으로 이동
                  },
                  child: const Text('설정하기')),
            ],
          );
        });
    return false;
  }
  return true;
}

class CustomIconButton extends StatelessWidget {
  final Icon icon;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const CustomIconButton({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4.0),
        ),
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: icon,
          ),
        ),
      ),
    );
  }
}

class DecimalTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: "");
    }

    final double value = double.parse(newValue.text);
    final String newText = value.toStringAsFixed(1);
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class ExpandableCustomIcon extends StatefulWidget {
  final bool isExpanded;
  final Duration duration;
  final IconData icon;
  final Color color;

  const ExpandableCustomIcon({
    super.key,
    required this.isExpanded,
    required this.icon,
    required this.color,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  ExpandableCustomIconState createState() => _ExpandableIconState._();
}

typedef ExpandableCustomIconState = _ExpandableIconState;

class _ExpandableIconState extends State<ExpandableCustomIcon>
    with SingleTickerProviderStateMixin {
  _ExpandableIconState._();

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0,
      end: 0.5,
    ).animate(_controller);

    if (widget.isExpanded) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(ExpandableCustomIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _animation,
      child: Icon(Icons.expand_more, color: widget.color),
    );
  }
}
