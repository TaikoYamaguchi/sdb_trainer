import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

const editorOrigin = 'https://supero-editor.invalid/';

Future<String> bundledEditorPage(AssetBundle assets) async {
  const base = 'assets/editor/';
  final scripts = await Future.wait(
    [
      'jquery.min.js',
      'jquery-migrate.min.js',
      'summernote-lite.min.js',
      'summernote-at-mention.js',
      'editor.js',
    ].map((name) => assets.loadString('$base$name')),
  );
  final font = await assets.load('${base}summernote.woff2');
  final css = (await assets.loadString('${base}summernote-lite.min.css'))
      .replaceAll(
        'url(font/summernote.woff2)',
        'url(data:font/woff2;base64,${base64Encode(font.buffer.asUint8List(font.offsetInBytes, font.lengthInBytes))})',
      );
  final random = Random.secure();
  final nonce = base64UrlEncode(List.generate(24, (_) => random.nextInt(256)));
  final tags = scripts
      .map(
        (js) =>
            '<script nonce="$nonce">${js.replaceAll(RegExp(r'</script', caseSensitive: false), r'<\/script')}</script>',
      )
      .join('\n');
  return '''<!DOCTYPE html><html><head><meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'nonce-$nonce'; style-src 'unsafe-inline'; img-src data:; font-src data:; frame-src 'none'; form-action 'none'; base-uri 'none'">
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>$css
body{margin:0}.note-statusbar,.note-toolbar{display:none}.dark,.dark .note-editable{background:#161616;color:#f4f4f4}.note-editable img{max-width:100%}
</style></head><body><div id="editor"></div>$tags</body></html>''';
}

class NotificationEditor extends StatefulWidget {
  const NotificationEditor({
    super.key,
    required this.onReady,
    required this.dark,
    this.pickImages,
  });
  final Future<List<PlatformFile>> Function()? pickImages;
  final VoidCallback onReady;
  final bool dark;
  @override
  State<NotificationEditor> createState() => NotificationEditorState();
}

class NotificationEditorState extends State<NotificationEditor> {
  late final WebViewController _web;
  bool _ready = false;
  Completer<void>? _pickerDone;
  bool _frozen = false;
  String? _failure;

  @override
  void initState() {
    super.initState();
    _web = WebViewController();
    _load();
  }

  Future<void> _load() async {
    try {
      await _web.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _web.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              !_ready && request.isMainFrame && request.url == editorOrigin
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onPageFinished: (url) async {
            if (!mounted ||
                _ready ||
                (url != editorOrigin && url != 'about:blank')) {
              return;
            }
            try {
              final exists = await _web.runJavaScriptReturningResult(
                'Boolean(window.superoEditor)',
              );
              if (exists.toString() != 'true') {
                throw StateError('Editor failed to initialize');
              }
              await _web.runJavaScript('superoEditor.theme(${widget.dark})');
              if (!mounted) return;
              setState(() => _ready = true);
              widget.onReady();
            } catch (_) {
              if (mounted) setState(() => _failure = '편집기를 열 수 없습니다.');
            }
          },
        ),
      );
      final page = await bundledEditorPage(rootBundle);
      if (mounted) await _web.loadHtmlString(page, baseUrl: editorOrigin);
    } catch (_) {
      if (mounted) setState(() => _failure = '편집기를 열 수 없습니다.');
    }
  }

  @override
  void didUpdateWidget(covariant NotificationEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready && widget.dark != oldWidget.dark) {
      _web.runJavaScript('superoEditor.theme(${widget.dark})');
    }
  }

  Future<String> _read(String expression) async {
    if (!_ready || !mounted) throw StateError('Editor unavailable');
    final raw = await _web.runJavaScriptReturningResult(
      'JSON.stringify({value:$expression})',
    );
    final decoded = jsonDecode(raw.toString());
    final object = decoded is String ? jsonDecode(decoded) : decoded;
    if (!mounted || object is! Map || object['value'] is! String) {
      throw StateError('Invalid editor response');
    }
    return object['value'] as String;
  }

  Future<String> html() => _read('superoEditor.html()');

  Future<String> freezeDraft() async {
    setState(() => _frozen = true);
    await _pickerDone?.future;
    await _run('superoEditor.lock(true)', allowFrozen: true);
    return html();
  }

  Future<void> resumeEditing() async {
    await _run('superoEditor.lock(false)', allowFrozen: true);
    if (mounted) setState(() => _frozen = false);
  }
  Future<void> _run(String code, {bool allowFrozen = false}) async {
    if (mounted && _ready && (!_frozen || allowFrozen)) await _web.runJavaScript(code);
  }

  Future<void> command(String name, [String? value]) =>
      _frozen ? Future.value() : _run('superoEditor.command(${jsonEncode(name)},${jsonEncode(value)})');
  Future<void> reset() => _frozen ? Future.value() : _run('superoEditor.reset()');

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<String?> _input(String label, [String initial = '']) async {
    if (_frozen) return null;
    await _run('superoEditor.save()');
    if (!mounted || _frozen) return null;
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: TextFormField(
          initialValue: initial,
          maxLines: label == 'HTML' ? 8 : 1,
          onChanged: (text) => value = text,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, value),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  Future<void> _pick() async {
    if (_pickerDone != null || _frozen || !_ready) return;
    final done = _pickerDone = Completer<void>();
    try {
      await _run('superoEditor.save()');
      if (!mounted) return;
      final files =
          await (widget.pickImages?.call() ??
              FilePicker.pickFiles(type: FileType.image));
      final images = StringBuffer();
      for (final file in files) {
        if (!mounted) return;
        final mime = const {
          'jpg': 'jpeg',
          'jpeg': 'jpeg',
          'png': 'png',
          'webp': 'webp',
          'gif': 'gif',
        }[file.extension?.toLowerCase()];
        if (mime == null) throw const FormatException('Unsupported image');
        final bytes = await file.xFile.readAsBytes();
        if (bytes.isEmpty) throw const FormatException('Empty file');
        images.write(
          '<img src="data:image/$mime;base64,${base64Encode(bytes)}">',
        );
      }
      if (mounted && images.isNotEmpty) {
        await _run('superoEditor.insert(${jsonEncode(images.toString())})', allowFrozen: true);
      }
    } catch (_) {
      _message('이미지를 불러올 수 없습니다.');
    } finally {
      _pickerDone = null;
      done.complete();
    }
  }

  Future<void> _link({required bool image}) async {
    final selection = image ? '' : await _read('superoEditor.selection()');
    if (!mounted) return;
    final value = await _input(image ? '이미지 주소' : '링크 주소');
    if (!mounted || value == null) return;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      _message('주소를 확인해주세요.');
      return;
    }
    final safe = const HtmlEscape().convert(value);
    final label = image
        ? ''
        : await _input('표시할 텍스트', selection.isEmpty ? value : selection);
    if (!mounted || label == null) return;
    final markup = image
        ? '<img src="$safe">'
        : '<a href="$safe">${const HtmlEscape().convert(label)}</a>';
    await _run('superoEditor.insert(${jsonEncode(markup)})');
  }

  Future<void> _open() async {
    final raw = await _read('superoEditor.link()');
    final uri = Uri.tryParse(raw);
    if (!mounted ||
        uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      _message('편집기에서 열 링크를 선택해주세요.');
      return;
    }
    await _run('superoEditor.save()');
    if (!mounted) return;
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        _message('링크를 열 수 없습니다.');
      }
    } on Exception {
      _message('링크를 열 수 없습니다.');
    } finally {
      if (mounted) await _run('superoEditor.restore()');
    }
  }

  Widget _button(String label, VoidCallback action) =>
      TextButton(onPressed: _ready && !_frozen ? action : null, child: Text(label));
  Widget _menu(String label, Map<String, VoidCallback> actions) =>
      PopupMenuButton<String>(
        enabled: _ready && !_frozen,
        tooltip: label,
        onSelected: (key) { if (!_frozen) actions[key]?.call(); },
        itemBuilder: (_) => [
          for (final text in actions.keys)
            PopupMenuItem(value: text, child: Text(text)),
        ],
        child: Padding(padding: const EdgeInsets.all(10), child: Text(label)),
      );

  @override
  Widget build(BuildContext context) {
    if (_failure != null) return Text(_failure!);
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _menu('문단', {
                for (final tag in [
                  'p',
                  'h1',
                  'h2',
                  'h3',
                  'h4',
                  'h5',
                  'h6',
                  'pre',
                  'blockquote',
                ])
                  tag: () => command('formatBlock', tag),
              }),
              _menu('글꼴', {
                for (final name in [
                  'Arial',
                  'Arial Black',
                  'Comic Sans MS',
                  'Courier New',
                  'Helvetica',
                  'Impact',
                  'Tahoma',
                  'Times New Roman',
                  'Verdana',
                ])
                  name: () => command('fontName', name),
              }),
              _menu('크기', {
                for (final size in [
                  '8',
                  '9',
                  '10',
                  '11',
                  '12',
                  '14',
                  '16',
                  '18',
                  '24',
                  '36',
                  '48',
                  '64',
                  '82',
                  '150',
                ])
                  size: () => command('fontSize', size),
              }),
              for (final entry in const {
                '굵게': 'bold',
                '기울임': 'italic',
                '밑줄': 'underline',
                '취소선': 'strikethrough',
                '위 첨자': 'superscript',
                '아래 첨자': 'subscript',
              }.entries)
                _button(entry.key, () => command(entry.value)),
              for (final entry in const {
                '글자색': 'foreColor',
                '배경색': 'backColor',
              }.entries)
                _button(entry.key, () async {
                  final color = await _input(entry.key, '#000000');
                  if (color != null &&
                      RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(color)) {
                    await command(entry.value, color);
                  }
                }),
              _menu('목록 및 정렬', {
                for (final entry in const {
                  '글머리': 'insertUnorderedList',
                  '번호': 'insertOrderedList',
                  '왼쪽': 'justifyLeft',
                  '가운데': 'justifyCenter',
                  '오른쪽': 'justifyRight',
                  '양쪽': 'justifyFull',
                  '들여쓰기': 'indent',
                  '내어쓰기': 'outdent',
                }.entries)
                  entry.key: () => command(entry.value),
              }),
              _button('링크', () => _link(image: false)),
              _button('링크 열기', _open),
              _button('이미지', _pick),
              _button('이미지 주소', () => _link(image: true)),
              _button('표', () => command('insertTable', '2x2')),
              _button('HTML', () async {
                final text = await html();
                if (!mounted) return;
                final changed = await _input('HTML', text);
                if (changed != null) {
                  await _run('superoEditor.setHtml(${jsonEncode(changed)})');
                }
              }),
            ],
          ),
        ),
        SizedBox(height: 320, child: WebViewWidget(controller: _web)),
      ],
    );
  }
}
