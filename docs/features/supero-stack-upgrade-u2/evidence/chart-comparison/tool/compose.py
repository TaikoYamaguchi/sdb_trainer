"""Materialize only the chart-related composition of the pinned prior app in a scratch package."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys

repo = Path(sys.argv[1]).resolve()
out = Path.cwd()
base = 'b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f'
reference = json.loads((repo/'docs/features/supero-stack-upgrade-u2/evidence/chart-reference-inputs.json').read_bytes())

def blob(path):
    return subprocess.check_output(['git','-C',str(repo),'show',f'{base}:{path}'])

def lines(path, first, last):
    return '\n'.join(blob(path).decode().splitlines()[first-1:last]) + '\n'

for path,digest in reference['source_sha256'].items():
    assert hashlib.sha256(blob(path)).hexdigest() == digest
for dest,path in {'lib/chart_index.dart':'flutter/lib/providers/chartIndexState.dart',
                  'assets/svg/multiply.svg':'flutter/assets/svg/multiply.svg',
                  'fonts/NotoSansKR-Regular.otf':'flutter/fonts/Noto_Sans_KR/NotoSansKR-Regular.otf'}.items():
    (out/dest).parent.mkdir(exist_ok=True,parents=True)
    (out/dest).write_bytes(blob(path))
(out/'test/inputs.json').write_text(json.dumps(reference,ensure_ascii=False))
weight = 'flutter/lib/pages/mystat/weight_card.dart'
stats = 'flutter/lib/pages/statistics/statics.dart'
exercise = 'flutter/lib/pages/search/exercise_guide.dart'
my = 'flutter/lib/pages/mystat/my_stat.dart'
# Retain the original first-party chart parents, toggles, gradient values, exercise
# list/row/set consumption and post-frame provider. The scratch entry supplies kg,
# synthetic data and no app services. Omit controls unrelated to chart observations.
imports = """import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart' as newer show Material, MaterialType;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'chart_index.dart';
import 'history_chart.dart';
"""
common = """
class UserdataProvider extends ChangeNotifier {
  UserdataProvider(this.userdata);
  final ({String weight_unit, List<BodyStat> bodyStats}) userdata;
}
class FixtureScreen extends StatefulWidget {
  const FixtureScreen(this.placement, this.exercises, {super.key});
  final String placement;
  final List<Exercises> exercises;
  @override
  State<FixtureScreen> createState()=>_FixtureState();
}
class _FixtureState extends State<FixtureScreen> {
  late ChartIndexProvider _chartIndexProvider;
  late UserdataProvider _userProvider;
  final _themeProvider=(userFontSize:0.8,);
  bool _bodyWeightChartIsOpen=true;
  List<Exercises> get _sdbChartData => widget.exercises;
  void _showMyDialog_NewWeight() {}
  Widget _bodyWeightListWidget(Object _) => const SizedBox.shrink();
  String? _content;
  bool _resetting=false;
  void _bindHistory() {
    final snapshot=jsonEncode(_sdbChartData);
    if (_content!=null && snapshot!=_content) {
      _resetting=true;
      _chartIndexProvider.initStaticChartPointIndex(-1);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _content==snapshot) setState(()=>_resetting=false);
      });
    }
    _content=snapshot;
  }
  @override
  void dispose() {
    if(widget.placement=='exercise') _chartIndexProvider.initStaticChartPointIndex(-1);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    _chartIndexProvider=context.read<ChartIndexProvider>();
    _userProvider=context.watch<UserdataProvider>();
    if(widget.placement=='exercise') _bindHistory();
    return switch(widget.placement) {
      'weight' => _myStat(),
      'statistics' => Scaffold(body:PageView(controller:_chartIndexProvider.isPageController,
          children:[const SizedBox(),_statsWeightWidget()])),
      'compact' => Scaffold(body:Builder(builder:(context)=>TextButton(
          onPressed:()=>_displayBodyWeightPushDialog(72.0,72.0),child:const Text('open')))),
      'exercise' => Scaffold(body:SingleChildScrollView(child:_chartWidget(context))),
      _ => throw ArgumentError(widget.placement)
    };
  }
"""
def replace_chart(s, exercise=False):
    first=s.index('SfCartesianChart(')
    end=s.index('])',first)+2
    series = ('[for(final r in _sdbChartData) (date:DateTime.parse(r.date!),actual:r.onerm!,goal:r.goal)]'
        if exercise else '[for(final r in _userProvider.userdata.bodyStats) (date:DateTime.parse(r.date!),actual:r.weight!,goal:r.weight_goal)]')
    expr = 'HistoryChart('+('key:ValueKey(_content),' if exercise else '')+'rows:'+series+', exercise:'+str(exercise).lower()+', gradient:LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:color,stops:stops)'
    if exercise:
        expr+=', onPoint:(index)=>_chartIndexProvider.changeStaticChartPointIndex(index)'
    return s[:first]+expr+')'+s[end:]

models = lines('flutter/lib/src/model/userdata.dart',107,140).split('\nclass ',1)[0]+'\n'
models += lines('flutter/lib/src/model/historydata.dart',108,148).split('\nclass CommentList')[0]+'\n'
models += lines('flutter/lib/src/model/workoutdata.dart',211,235).split('\nclass Setslist')[0]+'\n'
models = models.replace('namechange[parsedJson["name"]] ?? ','')
my_stat = 'Widget _myStat(){\n'+lines(my,110,131).replace('CalendarCard()','const SizedBox()').replace('WeightCard()','_calendarCard()').replace('appBar: _appbarWidget(),','')
weight_card = replace_chart(lines(weight,70,327))
statistics = replace_chart(lines(stats,286,503)).replace('Widget _weightWidget()', 'Widget _statsWeightWidget()')
compact = replace_chart(lines(stats,645,724))
dialog = "void _displayBodyWeightPushDialog(double weight, double goal) {\nconst weightChange='체중 기록'; const weightSuccess='합성 기록';\n"+lines(stats,588,643)
dialog = dialog.replace("child: Text('닫기',", "child: Text('닫기',").replace('color: Theme.of(context).primaryColorLight)),', "fontFamily:'Noto_Sans_KR',color: Theme.of(context).primaryColorLight)),")
guide = replace_chart(lines(exercise,771,1121),True)
guide = guide.replace('chartProvider.staticChartPointIndex == -1',
    '_resetting || chartProvider.staticChartPointIndex < 0 || chartProvider.staticChartPointIndex >= exercises.length')
guide = guide.replace('exuniq.goal.toStringAsFixed(1)', "exuniq.goal?.toStringAsFixed(1) ?? '—'")

# This upgraded segmented control uses extracted material_ui, even under the
# legacy Flutter MaterialApp. Supply its own transparent ink surface.
def segmented_surface(s):
    s=s.replace('style: TextStyle(\n                                      color: _bodyWeightChartIsOpen', "style: TextStyle(fontFamily:'Noto_Sans_KR', fontSize:12, height:1.2, decoration:TextDecoration.none, fontWeight:FontWeight.normal,\n                                      color: _bodyWeightChartIsOpen")
    s=s.replace('child: CustomSlidingSegmentedControl(', 'child: newer.Material(type:newer.MaterialType.transparency, textStyle:Theme.of(context).textTheme.bodyMedium, child: CustomSlidingSegmentedControl(fixedWidth:46, padding:0,')
    return s.replace('                            }),','                            })),',1)
weight_card=segmented_surface(weight_card)
statistics=segmented_surface(statistics)
models=models.replace('parsedJson["weight_goal"].toDouble()', 'parsedJson["weight_goal"]?.toDouble()')
(out/'lib/composition.dart').write_text(imports+models+common+my_stat+weight_card+statistics+compact+dialog+guide+'}\n')
