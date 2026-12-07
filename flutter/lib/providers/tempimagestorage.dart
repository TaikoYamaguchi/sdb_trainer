import 'package:flutter/widgets.dart';
import 'package:cross_file/cross_file.dart';

class TempImgStorage extends ChangeNotifier {
  List<XFile> _images = [];
  List<XFile> get images => _images;
  bool _isfeedcapture = false;
  bool get isfeedcapture => _isfeedcapture;

  dynamic setimg(dynamic imgs) {
    _images.addAll(imgs);
    notifyListeners();
    print('inserted ${_images.length}');
  }

  dynamic resetimg() {
    _images = [];
    print('inserted ${_images.length}');
  }

  dynamic onCapture(){
    _isfeedcapture = true;
  }

  dynamic offCapture(){
    _isfeedcapture = false;
  }

}
