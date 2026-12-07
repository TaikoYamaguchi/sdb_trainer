import 'package:flutter/widgets.dart';

class ChartIndexProvider extends ChangeNotifier {
  int _chartIndex = 0;
  int _staticIndex = 0;
  int _staticChartPointIndex = -1;
  final _isPageController = PageController(initialPage: 0);
  int get chartIndex => _chartIndex;
  int get staticIndex => _staticIndex;
  int get staticChartPointIndex => _staticChartPointIndex;

  PageController get isPageController => _isPageController;

  dynamic change(dynamic state) {
    _chartIndex = state;
    notifyListeners();
  }

  dynamic changeStaticIndex(dynamic state) {
    _staticIndex = state;
    notifyListeners();
  }

  dynamic changeStaticChartPointIndex(dynamic state) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _staticChartPointIndex = state;
      notifyListeners();
    });
  }

  dynamic initStaticChartPointIndex(dynamic state) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _staticChartPointIndex = -1;
      notifyListeners();
    });
  }

  dynamic changePageController(dynamic state) {
    _isPageController.jumpToPage(state);
    notifyListeners();
  }
}
