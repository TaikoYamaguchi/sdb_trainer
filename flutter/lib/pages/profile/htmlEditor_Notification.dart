import 'package:sdb_trainer/src/widgets/notification_images.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdb_trainer/src/widgets/notification_editor.dart';
import 'package:sdb_trainer/src/model/notification_draft.dart';
import 'package:sdb_trainer/providers/notification.dart';
import 'package:sdb_trainer/providers/popmanage.dart';
import 'package:provider/provider.dart';
import 'package:sdb_trainer/providers/themeMode.dart';


class NotificationHtmlEditor extends StatefulWidget {
  const NotificationHtmlEditor({super.key});

  @override
  NotificationHtmlEditorState createState() => _NotificationHtmlEditorState._();
}

typedef NotificationHtmlEditorState = _NotificationHtmlEditorState;

class _NotificationHtmlEditorState extends State<NotificationHtmlEditor> {
  _NotificationHtmlEditorState._();

  final _editor = GlobalKey<NotificationEditorState>();
  final _notiNameCtrl = TextEditingController();
  NotificationSubmission? _submission;
  NotificationDraft? _draft;
  double? _progress;
  bool _ready = false;
  bool _busy = false;

  bool get _locked => _busy || _submission?.createdId != null || _submission?.needsInspection == true;

  Future<void> _inspect() async {
    if (_busy) return;
    final provider = context.read<NotificationdataProvider>();
    setState(() => _busy = true);
    try {
      await provider.getdata();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      setState(() => _busy = false);
      final record = _submission?.inspect(provider.notificationdata);
      final records = record == null ? provider.notificationdata.notifications : [record];
      await showModalBottomSheet<void>(context: context, builder: (_) => SafeArea(child: ListView(
        children: [
          for (final notice in records)
            ExpansionTile(title: Text(notice.title), subtitle: Text('공지 #${notice.id} · 이미지 ${notice.images?.length ?? 0}개'),
              children: [NotificationContent(notice.content.html, notice.images)]),
          if (records.isEmpty) const ListTile(title: Text('등록된 공지가 없습니다.')),
        ],
      )));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('공지 목록을 불러올 수 없습니다.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_busy || !_ready) return;
    final route = ModalRoute.of(context);
    final submission = _submission ??= context.read<NotificationdataProvider>().beginSubmission(onProgress: (sent, total) {
      if (mounted && total > 0) setState(() => _progress = (sent / total).clamp(0.0, 1.0));
    });
    setState(() => _busy = true);
    try {
      final draft = submission.createdId == null
          ? NotificationDraft.fromHtml(_notiNameCtrl.text, await _editor.currentState!.freezeDraft())
          : _draft!;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      _draft = draft;
      await submission.submit(draft);
      if (mounted && route?.isCurrent == true) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('등록완료')));
    } catch (_) {
      if (!mounted || route?.isCurrent != true) return;
      if (!submission.needsInspection && submission.createdId == null) {
        await _editor.currentState?.resumeEditing();
        if (!mounted || route?.isCurrent != true) return;
      }
      final message = submission.needsInspection ? '처리 결과를 확인할 수 없습니다. 공지 목록을 확인해주세요.' : submission.createdId == null ? '공지사항을 등록할 수 없습니다.' :
          '공지사항이 등록되었습니다. 이미지 업로드를 다시 시도해주세요.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PopProvider>(builder: (_, provider, child) {
      bool canPop = provider.isprostacking;
      canPop == false
          ? null
          : [
              provider.profilestackdown(),
              provider.propopoff(),
              Future.delayed(Duration.zero, () async {
                if (!context.mounted) return;
                Navigator.of(context).pop();
              })
            ];
      return PopScope(
        onPopInvokedWithResult: (didPop, _) { if (didPop) _submission?.cancel(); },
        child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: _appbarWidget(),
        body: _htmlEditorWidget(),
      ));
    });
  }

  PreferredSizeWidget _appbarWidget() {
    var btnDisabled = false;
    return PreferredSize(
        preferredSize: const Size.fromHeight(40.0), // here the desired height
        child: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_outlined),
            color: Theme.of(context).primaryColorLight,
            onPressed: () {
              btnDisabled == true
                  ? null
                  : [
                      Navigator.of(context).pop(),
                      btnDisabled = true,
                    ];
            },
          ),
          title: Text(
            "공지사항",
            textScaler: TextScaler.linear(1.5),
            style: TextStyle(color: Theme.of(context).primaryColorLight),
          ),
          backgroundColor: Theme.of(context).canvasColor,
        ));
  }

  Widget _titleWidget() {
    return MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
      child: TextField(
        onChanged: (value) {},
        style: TextStyle(
          color: Theme.of(context).primaryColorLight,
        ),
        textAlign: TextAlign.start,
        enabled: !_locked,
        controller: _notiNameCtrl,
        decoration: InputDecoration(
          filled: true,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 1),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide:
                BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _htmlEditorWidget() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (_busy) LinearProgressIndicator(value: _progress),
            if (_submission?.needsInspection == true)
              TextButton(onPressed: _busy ? null : _inspect, child: const Text('공지 목록 확인')),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text("Title:",
                    textScaler: TextScaler.linear(1.5),
                    style: TextStyle(
                        color: Theme.of(context).primaryColorLight,
                        fontWeight: FontWeight.bold)),
                Expanded(child: _titleWidget())
              ],
            ),
            SizedBox(
              height: 16,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text("Contents:",
                  textScaler: TextScaler.linear(1.5),
                  style: TextStyle(
                      color: Theme.of(context).primaryColorLight,
                      fontWeight: FontWeight.bold)),
            ),
            SizedBox(
              height: 5,
            ),
            ExcludeFocus(excluding: _locked, child: IgnorePointer(
              ignoring: _locked,
              child: NotificationEditor(key: _editor, dark: context.watch<ThemeProvider>().userThemeDark == 'dark',
                onReady: () => setState(() => _ready = true)),
            )),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  TextButton(
                    style:
                        TextButton.styleFrom(backgroundColor: Colors.blueGrey),
                    onPressed: _locked ? null : () {
                      _editor.currentState?.command('undo');
                    },
                    child: Text('Undo', style: TextStyle(color: Colors.white)),
                  ),
                  SizedBox(
                    width: 16,
                  ),
                  TextButton(
                    style:
                        TextButton.styleFrom(backgroundColor: Colors.blueGrey),
                    onPressed: _locked ? null : () {
                      _editor.currentState?.reset();
                    },
                    child: Text('Reset', style: TextStyle(color: Colors.white)),
                  ),
                  SizedBox(
                    width: 16,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary),
                    onPressed: !_ready || _busy || _submission?.needsInspection == true || _submission?.complete == true ? null : _submit,
                    child: Text(_submission?.createdId != null && _submission?.complete == false
                        ? '이미지 업로드 재시도' : 'Submit', style: const TextStyle(color: Colors.white)),
                  ),
                  SizedBox(
                    width: 16,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary),
                    onPressed: _locked ? null : () {
                      _editor.currentState?.command('redo');
                    },
                    child: Text(
                      'Redo',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            /*
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(result),
            ),

             */
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _submission?.cancel();
    _notiNameCtrl.dispose();
    super.dispose();
  }
}
