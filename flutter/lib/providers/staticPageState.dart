import 'package:flutter/widgets.dart';

class StaticPageProvider extends ChangeNotifier {
  bool _isChartWidget = true;
  bool get isChartWidget => _isChartWidget;
  dynamic change(dynamic state) {
    _isChartWidget = state;
    notifyListeners();
  }
}
