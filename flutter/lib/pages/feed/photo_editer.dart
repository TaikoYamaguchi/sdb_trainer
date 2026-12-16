import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/tempimagestorage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sdb_trainer/src/model/historydata.dart' as hisdata;

// ignore: must_be_immutable
class PhotoEditor extends StatefulWidget {
  final hisdata.SDBdata sdbdata;
  ImageSource imageSource;

  PhotoEditor({super.key, required this.sdbdata, required this.imageSource});

  @override
  State<PhotoEditor> createState() => _PhotoEditorState();
}

class _PhotoEditorState extends State<PhotoEditor> {
  List<GlobalKey> repaintkey = [];
  final List<XFile> _image = [];
  final ImagePicker _picker = ImagePicker();
  bool _isabsorb = false;
  int curpage = 0;
  final List<Pair> _settings = [];
  dynamic _tempImgStrage;
  PageController controller =
      PageController(viewportFraction: 0.93, keepPage: true);
  bool _picking = false;
  bool _closed = false;
  final _ownerEpoch = AccountSessions.platform.epoch;
  bool get _current => mounted && !_closed && AccountSessions.platform.current(_ownerEpoch);
  @override
  void initState() {
    super.initState();
    _initList();
    _getImage(widget.imageSource);
  }

  void _initList() {
    _settings.add(Pair(true, 0));
  }

  Future<void> _getImage(ImageSource imageSource) async {
    if (_picking || !_current) return;
    _picking = true;
    try {
      final selected = <XFile>[];
      if (imageSource == ImageSource.gallery) {
        selected.addAll(await _picker.pickMultiImage(imageQuality: 30));
      } else {
        final photo = await _picker.pickImage(source: imageSource, imageQuality: 30);
        if (photo != null) selected.add(photo);
      }
      if (!mounted || !_current) return;
      if (selected.isEmpty) {
        if (_image.isEmpty) Navigator.of(context).pop();
        return;
      }
      setState(() {
        _image.addAll(selected);
        repaintkey = List.generate(_image.length, (i) => GlobalKey(debugLabel: 'key_$i'));
        while (_settings.length < _image.length) {
          _settings.add(Pair(true, 0));
        }
      });
    } catch (_) {
      if (mounted && _current) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('사진을 가져올 수 없습니다.')));
        if (_image.isEmpty) Navigator.of(context).pop();
      }
    } finally {
      _picking = false;
    }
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
          actions: [
            IconButton(
              iconSize: 30,
              icon: const Icon(Icons.check_rounded),
              color: Theme.of(context).primaryColorLight,
              onPressed: _export,
            )
          ],
          title: Row(
            children: [
              Text(
                "사진 편집",
                textScaler: TextScaler.linear(1.7),
                style: TextStyle(color: Theme.of(context).primaryColorLight),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  Future<void> _export() async {
    if (_isabsorb || !_current || _image.isEmpty) return;
    setState(() => _isabsorb = true);
    final exported = <XFile>[];
    try {
      final dir = Platform.isAndroid ? await getExternalStorageDirectory() : await getApplicationDocumentsDirectory();
      if (dir == null) throw StateError('Storage unavailable');
      for (var i = 0; i < _image.length; i++) {
        if (!_current) return;
        await controller.animateToPage(i, duration: const Duration(milliseconds: 500), curve: Curves.linear);
        if (!_current) return;
        final boundary = repaintkey[i].currentContext?.findRenderObject() as RenderRepaintBoundary?;
        if (boundary == null) throw StateError('Image unavailable');
        final image = await boundary.toImage(pixelRatio: 5.0);
        try {
          final bytes = await image.toByteData(format: ImageByteFormat.png);
          if (!_current) return;
          if (bytes == null) throw StateError('Image could not be encoded');
          final file = File('${dir.path}/stamp_image_${DateTime.now().microsecondsSinceEpoch}_$i.png');
          exported.add(XFile(file.path));
          await file.writeAsBytes(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
        } finally {
          image.dispose();
        }
      }
      if (!mounted || !_current) return;
      _tempImgStrage.setimg(List<XFile>.of(exported));
      exported.clear();
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted && _current) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('사진을 저장할 수 없습니다.')));
      }
    } finally {
      for (final image in exported) {
        try { await File(image.path).delete(); } on FileSystemException { /* Already removed. */ }
      }
      if (mounted && _current) setState(() => _isabsorb = false);
    }
  }

  Widget _watermarkTitle(dynamic index) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Supero",
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _settings[index].a ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _watermarkSet(dynamic index) {
    List exlist = widget.sdbdata.exercises;
    num setNumber = 0;
    for (int i = 0; i < exlist.length; i++) {
      setNumber += exlist[i].sets.length;
    }
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            // The package's TypIconData subclasses IconData, now final in Flutter.
            const IconData(0xe095, fontFamily: 'Typicons', fontPackage: 'typicons_flutter'),
            color: _settings[index].a ? Colors.white : Colors.black,
          ),
          Text(
            "${setNumber}Sets",
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _settings[index].a ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _watermarkWorkoutTime(dynamic index) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.timer,
            color: _settings[index].a ? Colors.white : Colors.black,
          ),
          Text(
            '${(widget.sdbdata.workout_time / 60).floor().toString()}:${widget.sdbdata.workout_time % 60}',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _settings[index].a ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _photowidget(dynamic rpkey, dynamic index) {
    return RepaintBoundary(
        key: rpkey,
        child: _settings[index].b == 0
            ? _basicPhotoWidget(index)
            : _photoTitleWidget(index));
  }

  Widget _basicPhotoWidget(dynamic index) {
    return Stack(children: [
      Container(
        height: MediaQuery.of(context).size.width,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
            image: DecorationImage(
          image: FileImage(File(_image[index].path)),
          fit: BoxFit.cover,
        )),
      ),
      Positioned(top: 5, right: 5, child: _watermarkTitle(index)),
      Positioned(bottom: 5, left: 5, child: _watermarkWorkoutTime(index)),
      Positioned(bottom: 5, right: 5, child: _watermarkSet(index))
    ]);
  }

  Widget _photoTitleWidget(dynamic index) {
    return Stack(children: [
      Container(
        height: MediaQuery.of(context).size.width,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
            image: DecorationImage(
          image: FileImage(File(_image[index].path)),
          fit: BoxFit.cover,
        )),
      ),
      Positioned(top: 5, right: 5, child: _watermarkTitle(index)),
    ]);
  }

  Widget photoBox() {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: AbsorbPointer(
        absorbing: _isabsorb,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(width: 20),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _settings[curpage].a = true;
                      });
                    },
                    child: Text('White',
                        style: TextStyle(
                          color: Theme.of(context).primaryColorLight,
                          fontWeight: _settings[curpage].a
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 16,
                        )),
                  ),
                  Container(width: 20),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _settings[curpage].a = false;
                      });
                    },
                    child: Text('Black',
                        style: TextStyle(
                          color: Theme.of(context).primaryColorLight,
                          fontWeight: _settings[curpage].a
                              ? FontWeight.normal
                              : FontWeight.bold,
                          fontSize: 16,
                        )),
                  ),
                ],
              ),
              Container(height: 10),
              SizedBox(
                height: MediaQuery.of(context).size.width * 0.93 - 16,
                child: PageView.builder(
                    controller: controller,
                    onPageChanged: (int page) {
                      setState(() {
                        curpage = page;
                      });
                    },
                    itemCount: _image.length + 1,
                    itemBuilder: (context, int index) {
                      return Padding(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                          child: index == _image.length
                              ? GestureDetector(
                                  onTap: () {
                                    _displayPhotoAlert();
                                  },
                                  child: Icon(Icons.add_photo_alternate,
                                      color:
                                          Theme.of(context).primaryColorLight,
                                      size: 120),
                                )
                              : KeepAlivePage(
                                  child:
                                      _photowidget(repaintkey[index], index)));
                    }),
              ),
              SizedBox(
                height: 102,
                child: ListView(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _settings[curpage].b = 0;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: _settings[curpage].b == 0
                                ? Theme.of(context).indicatorColor
                                : Theme.of(context).canvasColor,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(5)),
                          ),
                          child: Card(
                            elevation: 5,
                            child: Column(
                              children: [
                                Container(
                                  height: 70,
                                  width: 70,
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(5)),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Align(
                                          alignment: Alignment.topRight,
                                          child: Padding(
                                            padding: EdgeInsets.all(3.0),
                                            child: Text('Supero',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          )),
                                      Padding(
                                        padding: EdgeInsets.all(3.0),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Time',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            Text('Sets',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold))
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 22,
                                  child: Center(
                                    child: Text('Basic',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _settings[curpage].b = 1;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: _settings[curpage].b == 1
                                ? Theme.of(context).indicatorColor
                                : Theme.of(context).canvasColor,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(5)),
                          ),
                          child: Card(
                            elevation: 5,
                            child: Column(
                              children: [
                                Container(
                                  height: 70,
                                  width: 70,
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(5)),
                                  ),
                                  child: const Center(
                                      child: Text('Supero',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold))),
                                ),
                                const SizedBox(
                                  height: 22,
                                  child: Center(
                                    child: Text('Title',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    ]),
              ),
              Container(height: 15),
            ],
          ),
        ),
      ),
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
                                disabledForegroundColor:
                                    const Color.fromRGBO(246, 58, 64, 20),
                                padding: const EdgeInsets.all(12.0),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                _getImage(ImageSource.camera);
                              },
                              child: Column(
                                children: [
                                  Icon(Icons.camera_alt,
                                      size: 24,
                                      color: Theme.of(context).highlightColor),
                                  Text('촬영',
                                      textScaler: TextScaler.linear(1.3),
                                      style: TextStyle(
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
                                //_getImage(ImageSource.gallery);
                                Navigator.pop(context);
                                _getImage(ImageSource.gallery);
                              },
                              child: Column(
                                children: [
                                  Icon(Icons.collections,
                                      size: 24,
                                      color: Theme.of(context).highlightColor),
                                  Text('갤러리',
                                      textScaler: TextScaler.linear(1.3),
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .highlightColor)),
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

  @override
  Widget build(BuildContext context) {
    _tempImgStrage = Provider.of<TempImgStorage>(context, listen: false);
    return PopScope(onPopInvokedWithResult: (didPop, _) { if (didPop) _closed = true; },
      child: Scaffold(appBar: _appbarWidget(), body: photoBox()));
  }

  @override
  void dispose() {
    _closed = true;
    controller.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    debugPrintSynchronously('deactivate');
    super.deactivate();
  }
}

class Pair<T1, T2> {
  T1 a;
  T2 b;

  Pair(this.a, this.b);
}

class KeepAlivePage extends StatefulWidget {
  final Widget child;
  const KeepAlivePage({super.key, required this.child});

  @override
  KeepAlivePageState createState() => _KeepAlivePageState._();
}

typedef KeepAlivePageState = _KeepAlivePageState;

class _KeepAlivePageState extends State<KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  _KeepAlivePageState._();

  @override
  Widget build(BuildContext context) {
    /// Dont't forget this
    super.build(context);

    return widget.child;
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}
