import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:sdb_trainer/pages/mystat/calendar_card.dart';
import 'package:sdb_trainer/pages/mystat/weight_card.dart';
import 'package:sdb_trainer/providers/userdata.dart';
import 'package:intl/intl.dart';
import '../../src/model/historydata.dart';
import 'package:sdb_trainer/providers/chartIndexState.dart';
import 'package:sdb_trainer/providers/staticPageState.dart';
import 'package:provider/provider.dart';

class MyStat extends StatefulWidget {
  const MyStat({super.key});

  @override
  MyStatState createState() => _MyStatState._();
}

typedef MyStatState = _MyStatState;

class _MyStatState extends State<MyStat> with TickerProviderStateMixin {
  _MyStatState._();

  List<Widget> statSliders = [];

  late Map<DateTime, List<SDBdata>> selectedEvents;
  DateFormat dateFormat = DateFormat("yyyy-MM-dd");
  final TextEditingController _exSearchCtrl = TextEditingController(text: "");

  late StreamSubscription<bool> keyboardSubscription;

  @override
  void initState() {
    var keyboardVisibilityController = KeyboardVisibilityController();
    keyboardSubscription =
        keyboardVisibilityController.onChange.listen((bool visible) {
      if (mounted && !visible) {
        FocusScope.of(context).unfocus();
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    keyboardSubscription.cancel();
    _exSearchCtrl.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    debugPrintSynchronously('deactivate');
    super.deactivate();
  }

  PreferredSizeWidget _appbarWidget() {
    return PreferredSize(
        preferredSize: const Size.fromHeight(40.0), // here the desired height
        child: AppBar(
          elevation: 0,
          title: Consumer2<ChartIndexProvider, StaticPageProvider>(
              builder: (builder, provider1, provider2, child) {
            return Row(
              children: [
                Text("분석",
                    textScaler: TextScaler.linear(1.5),
                    style:
                        TextStyle(color: Theme.of(context).primaryColorLight)),
              ],
            );
          }),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<UserdataProvider>(context, listen: false);

    List<Widget> statSliders = [
      CalendarCard(),
      WeightCard(),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _appbarWidget(),
      body: Container(
          child: CarouselSlider(
        options: CarouselOptions(
          viewportFraction: 0.87,
          height: MediaQuery.of(context).size.height,
          enlargeFactor: 0.25,
          autoPlay: false,
          aspectRatio: 1,
          enlargeCenterPage: true,
        ),
        items: statSliders,
      )),
    );
  }



}
