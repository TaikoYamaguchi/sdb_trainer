import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart' show XFile;

class TempImgStorage extends ChangeNotifier {
  List<XFile> _images = [];
  List<XFile> get images => _images;
  bool _isfeedcapture = false;
  bool get isfeedcapture => _isfeedcapture;

  dynamic setimg(dynamic imgs) {
    _images.addAll(imgs);
    notifyListeners();
    debugPrintSynchronously('inserted ${_images.length}');
  }

  dynamic resetimg() {
    _images = [];
    debugPrintSynchronously('inserted ${_images.length}');
  }

  dynamic onCapture(){
    _isfeedcapture = true;
  }

  dynamic offCapture(){
    _isfeedcapture = false;
  }

}
