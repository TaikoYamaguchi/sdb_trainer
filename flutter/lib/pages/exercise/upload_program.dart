import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:dio/dio.dart' show CancelToken;
import 'package:sdb_trainer/src/utils/account_upload.dart';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:chips_choice/chips_choice.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/providers/famous.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/repository/famous_repository.dart';
import 'package:sdb_trainer/src/model/workoutdata.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:async';

// ignore: must_be_immutable
class ProgramUpload extends StatefulWidget {
  Routinedatas program;
  ProgramUpload({
    super.key,
    required this.program,
  });

  @override
  ProgramUploadState createState() => _ProgramUploadState._();
}

typedef ProgramUploadState = _ProgramUploadState;

class _ProgramUploadState extends State<ProgramUpload> {
  _ProgramUploadState._();

  dynamic _famousdataProvider;
  dynamic _btnDisabled;
  final TextEditingController _famousimageCtrl =
      TextEditingController(text: "");
  final TextEditingController _programtitleCtrl =
      TextEditingController(text: "");
  final TextEditingController _programcommentCtrl =
      TextEditingController(text: "");
  File? _image;
  final ImagePicker _picker = ImagePicker();
  XFile? _selectImage;
  XFile? _submittedPoster;
  int? _createdId;
  bool _picking = false;
  bool _busy = false;
  bool _needsInspection = false;
  double? _progress;
  final _cancelUpload = CancelToken();
  String name = "";
  List<String> items = ['뉴비', '초급', '중급', '상급', '엘리트'];
  var selectedItem = '뉴비';
  Map item_map = {"뉴비": 0, "초급": 1, '중급': 2, '상급': 3, '엘리트': 4};

  List<String> items2 = ['기타', '근비대', '근력', '근지구력', '바디빌딩', '파워리프팅', '역도'];
  List<String> selectedItem2 = [];
  Map item_map2 = {
    "기타": 0,
    "근비대": 1,
    '근력': 2,
    '근지구력': 3,
    '바디빌딩': 4,
    '파워리프팅': 5,
    '역도': 6
  };

  @override
  void initState() {
    super.initState();
  }

  Future _getImage(ImageSource imageSource) async {
    if (_busy || _picking || _needsInspection) return;
    _picking = true;
    final epoch = AccountSessions.platform.epoch;
    try {
      final selected = await _picker.pickImage(source: imageSource, imageQuality: 30);
      if (!mounted || _cancelUpload.isCancelled || selected == null || !AccountSessions.platform.current(epoch)) return;
      setState(() {
        _selectImage = selected;
        _image = File(selected.path);
        if (_createdId != null) _submittedPoster = selected;
      });
    } catch (_) {
      if (mounted && !_cancelUpload.isCancelled) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('사진을 가져올 수 없습니다.')));
    } finally {
      _picking = false;
    }
  }

  PreferredSizeWidget _appbarWidget() {
    _btnDisabled = false;
    return PreferredSize(
        preferredSize: const Size.fromHeight(40.0), // here the desired height
        child: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_outlined),
            color: Theme.of(context).primaryColorLight,
            onPressed: () {
              _btnDisabled == true
                  ? null
                  : [
                      _btnDisabled = true,
                      Navigator.of(context).pop(),
                    ];
            },
          ),
          title: Text(
            "나의 Program 공유",
            textScaler: TextScaler.linear(1.5),
            style: TextStyle(
              color: Theme.of(context).primaryColorLight,
            ),
          ),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  Widget _exerciseDoneWidget() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(12.0),
                alignment: Alignment.centerLeft,
                child: Text("Program 이름:",
                    textScaler: TextScaler.linear(2.1),
                    style: TextStyle(
                        color: Theme.of(context).primaryColorLight,
                        fontWeight: FontWeight.bold)),
              ),
              _titleWidget(),
              Container(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Program 난이도:",
                        textScaler: TextScaler.linear(2.1),
                        style: TextStyle(
                            color: Theme.of(context).primaryColorLight,
                            fontWeight: FontWeight.bold)),
                    SizedBox(
                        width: MediaQuery.of(context).size.width * 2 / 5,
                        child: DropdownButtonFormField(
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: Theme.of(context).primaryColorLight,
                                  width: 1),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                  width: 1.5),
                            ),
                          ),
                          hint: Align(
                              alignment: Alignment.center,
                              child: Text(
                                '난이도',
                                style: TextStyle(
                                    color: Theme.of(context).primaryColorLight),
                              )),
                          items: items
                              .map((item) => DropdownMenuItem<String>(
                                  value: item,
                                  child: Align(
                                      alignment: Alignment.center,
                                      child: Text(
                                        item,
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .primaryColorLight),
                                      ))))
                              .toList(),
                          onChanged: (item) =>
                              setState(() => selectedItem = item as String),
                        )),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Program 목적:",
                        textScaler: TextScaler.linear(2.1),
                        style: TextStyle(
                            color: Theme.of(context).primaryColorLight,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              pulposechip(),
              Container(
                padding: const EdgeInsets.all(12.0),
                alignment: Alignment.centerLeft,
                child: Text("Program 설명:",
                    textScaler: TextScaler.linear(1.7),
                    style: TextStyle(
                        color: Theme.of(context).primaryColorLight,
                        fontWeight: FontWeight.bold)),
              ),
              _commentWidget(),
              Container(
                height: 10,
              ),
              SizedBox(
                height: 150,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Card(
                    color: Theme.of(context).cardColor,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40.0, vertical: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: 120,
                                child: Center(
                                    child: Icon(Icons.fitness_center,
                                        color:
                                            Theme.of(context).primaryColorLight,
                                        size: 40)),
                              ),
                              SizedBox(
                                  width: 120,
                                  child: Center(
                                      child: Icon(Icons.celebration,
                                          color: Theme.of(context)
                                              .primaryColorLight,
                                          size: 40))),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                  width: 120,
                                  child: Center(
                                    child: Text("Program 기간",
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .primaryColorLight)),
                                  )),
                              SizedBox(
                                  width: 120,
                                  child: Center(
                                    child: Text("신기록",
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .primaryColorLight)),
                                  ))
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: 120,
                                child: Center(
                                  child: Text(
                                      '${widget.program.exercises[0].plans.length.toString()}days',
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .primaryColorLight)),
                                ),
                              ),
                              SizedBox(
                                  width: 120,
                                  child: Center(
                                      child: Text("0",
                                          style: TextStyle(
                                              color: Theme.of(context)
                                                  .primaryColorLight)))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 200,
                width: MediaQuery.of(context).size.width,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Card(
                    color: Theme.of(context).cardColor,
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40.0, vertical: 8.0),
                        child: GestureDetector(
                          child: _image == null
                              ? Icon(Icons.add_photo_alternate,
                                  color: Theme.of(context).primaryColorLight,
                                  size: 120)
                              : Image.file(File(_image!.path)),
                          onTap: () {
                            _displayPhotoAlert();
                          },
                        )),
                  ),
                ),
              ),
            ]),
          ),
        ),
        _exerciseDoneButton()
      ],
    );
  }

  void _displayPhotoAlert() {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Theme.of(context).cardColor,
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 20.0),
                      child: Text("사진을 올릴 방법을 고를 수 있어요",
                          textScaler: TextScaler.linear(1.3),
                          style: TextStyle(
                              color: Theme.of(context).primaryColorLight)),
                    ),
                    Row(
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
                                padding: const EdgeInsets.all(8.0),
                              ),
                              onPressed: () {
                                _getImage(ImageSource.camera);
                                Navigator.pop(context);
                              },
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.camera_alt,
                                    size: 24,
                                    color: Theme.of(context).primaryColorLight,
                                  ),
                                  Text('촬영',
                                      textScaler: TextScaler.linear(1.3),
                                      style: TextStyle(
                                        color:
                                            Theme.of(context).primaryColorLight,
                                      )),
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
                                padding: const EdgeInsets.all(8.0),
                              ),
                              onPressed: () {
                                _getImage(ImageSource.gallery);
                                Navigator.pop(context);
                              },
                              child: Column(
                                children: [
                                  Icon(Icons.collections,
                                      size: 24,
                                      color:
                                          Theme.of(context).primaryColorLight),
                                  Text('갤러리',
                                      textScaler: TextScaler.linear(1.3),
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .primaryColorLight)),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        });
  }

  Widget pulposechip() {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: Consumer<FamousdataProvider>(builder: (context, provider, child) {
        return ChipsChoice<String>.multiple(
          value: provider.tags,
          onChanged: (val) {
            provider.settags(val);
          },
          choiceItems: C2Choice.listFrom<String, String>(
            source: items2,
            value: (i, v) => v,
            label: (i, v) => v,
            tooltip: (i, v) => v,
          ),
          wrapped: true,
          choiceStyle: C2ChipStyle.filled(
            selectedStyle: C2ChipStyle(
              backgroundColor: Theme.of(context).primaryColor,
            ),
            color: Color(0xff40434e),
          ),
        );
      }),
    );
  }

  Widget _exerciseDoneButton() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: SizedBox(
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
              onPressed: _busy || _needsInspection ? null : _submitProgram,
              child: _busy ? LinearProgressIndicator(value: _progress) : Text(_createdId == null ? "운동 등록" : "이미지 업로드 재시도",
                  textScaler: TextScaler.linear(1.7),
                  style:
                      TextStyle(color: Theme.of(context).primaryColorLight)))),
    );
  }

  Future<void> _submitProgram() async {
    if (_busy || _needsInspection) return;
    setState(() { _busy = true; _progress = null; });
    final epoch = AccountSessions.platform.epoch;
    final route = ModalRoute.of(context);
    bool current() => mounted && route?.isCurrent == true && !_cancelUpload.isCancelled && AccountSessions.platform.current(epoch);
    var dispatched = false;
    try {
      final owner = await AccountSessions.platform.active();
      if (!current()) return;
      if (_createdId == null) {
        _submittedPoster = _selectImage;
        dispatched = true;
        final created = await ProgramPost(
                  image: _famousimageCtrl.text,
                  routinedata: Routinedatas(
                    name: _programtitleCtrl.text,
                    mode: widget.program.mode,
                    exercises: [
                      Program(
                          progress: 0, plans: widget.program.exercises[0].plans)
                    ],
                    routine_time: _programcommentCtrl.text,
                  ),
                  type: 0,
                  user_email: owner.email!,
                  level: item_map[selectedItem],
                  category: _famousdataProvider.tags,
                ).postProgram();
        if (!current()) return;
        final id = created['id'];
        if (id is! int || id <= 0 || created['user_email'] != owner.email) throw const FormatException('Unconfirmed program');
        _createdId = id;
      }
      final poster = _submittedPoster;
      if (poster != null) {
        dispatched = true;
        await FamousImageEdit(famous_id: _createdId!, file: poster.path,
            owner: owner, cancellation: _cancelUpload, onProgress: (sent, total) {
          if (current() && total > 0) setState(() => _progress = sent / total);
        }).patchFamousImage();
      }
      if (!mounted || !current()) return;
      final programs = context.read<FamousdataProvider>();
      final refreshed = await programs.getdata();
      if (!mounted || !current()) return;
      if (refreshed == false) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('등록되었습니다. 프로그램 목록을 불러올 수 없습니다.'),
          action: SnackBarAction(label: '다시 불러오기', onPressed: () {
            if (AccountSessions.platform.current(epoch)) programs.getdata();
          })));
      }
      programs.emptytags();
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted || !current()) return;
      _needsInspection = dispatched && error is! WriteRejected;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_needsInspection
          ? '처리 결과를 확인할 수 없습니다. 프로그램 목록을 확인해주세요.' : '등록하지 못했습니다. 다시 시도해주세요.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _titleWidget() {
    _programtitleCtrl.text == ""
        ? _programtitleCtrl.text = widget.program.name
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: TextFormField(
          controller: _programtitleCtrl,
          decoration: InputDecoration(
              prefixIcon:
                  Icon(Icons.edit, color: Theme.of(context).primaryColorLight),
              labelText: 'Program 이름을 바꿀 수 있어요',
              labelStyle: TextStyle(color: Theme.of(context).primaryColorLight),
              border: OutlineInputBorder(
                borderSide: BorderSide(
                    color: Theme.of(context).primaryColorLight, width: 1.5),
                borderRadius: BorderRadius.circular(5.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                    color: Theme.of(context).primaryColorLight, width: 1.5),
                borderRadius: BorderRadius.circular(5.0),
              ),
              fillColor: Theme.of(context).primaryColorLight),
          style: TextStyle(color: Theme.of(context).primaryColorLight)),
    );
  }

  Widget _commentWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: TextFormField(
          controller: _programcommentCtrl,
          keyboardType: TextInputType.multiline,
          //expands: true,
          maxLines: null,
          decoration: InputDecoration(
              prefixIcon:
                  Icon(Icons.edit, color: Theme.of(context).primaryColorLight),
              labelText: 'Program을 설명해주세요',
              labelStyle: TextStyle(color: Theme.of(context).primaryColorLight),
              border: OutlineInputBorder(
                borderSide: BorderSide(
                    color: Theme.of(context).primaryColorLight, width: 2.0),
                borderRadius: BorderRadius.circular(5.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                    color: Theme.of(context).primaryColorLight, width: 2.0),
                borderRadius: BorderRadius.circular(5.0),
              ),
              fillColor: Theme.of(context).primaryColorLight),
          style: TextStyle(color: Theme.of(context).primaryColorLight)),
    );
  }

  @override
  Widget build(BuildContext context) {
    _famousdataProvider =
        Provider.of<FamousdataProvider>(context, listen: false);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) { if (didPop) _cancelUpload.cancel(); },
      child: Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: _appbarWidget(),
      body: _exerciseDoneWidget(),
    ));
  }

  @override
  void dispose() {
    _cancelUpload.cancel();
    _famousimageCtrl.dispose();
    _programtitleCtrl.dispose();
    _programcommentCtrl.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    debugPrintSynchronously('deactivate');
    super.deactivate();
  }
}
