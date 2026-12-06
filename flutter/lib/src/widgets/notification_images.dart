import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:url_launcher/url_launcher.dart';

String? notificationImageUrl(String? source, List<dynamic>? uploads) {
  if (source == null) return null;
  final index = int.tryParse(source);
  if (index != null) {
    if (uploads == null ||
        index < 0 ||
        index >= uploads.length ||
        uploads[index] is! String) {
      return null;
    }
    source = uploads[index] as String;
  }
  final uri = Uri.tryParse(source);
  return uri != null &&
          uri.host.isNotEmpty &&
          {'http', 'https'}.contains(uri.scheme)
      ? source
      : null;
}

/// Render saved HTML as Flutter content. Links and media open only on a reader's tap.
class NotificationContent extends StatelessWidget {
  const NotificationContent(this.html, this.uploads, {super.key, this.open});
  final String html;
  final List<dynamic>? uploads;
  final Future<bool> Function(Uri)? open;

  Widget _link(String label, String? source) {
    final valid = notificationImageUrl(source, null);
    if (valid == null) return Text(label);
    final uri = Uri.parse(valid);
    return InkWell(
      onTap: () =>
          open?.call(uri) ??
          launchUrl(uri, mode: LaunchMode.externalApplication),
      child: Text(
        label.isEmpty ? valid : label,
        style: const TextStyle(decoration: TextDecoration.underline),
      ),
    );
  }

  InlineSpan _span(dom.Node node, TextStyle style) {
    if (node is dom.Text) return TextSpan(text: node.data, style: style);
    if (node is! dom.Element) return const TextSpan();
    final tag = node.localName;
    switch (tag) {
      case 'script':
      case 'style':
      case 'object':
      case 'embed':
      case 'form':
        return const TextSpan();
      case 'br':
        return const TextSpan(text: '\n');
      case 'img':
        final url = notificationImageUrl(node.attributes['src'], uploads);
        final alt = node.attributes['alt'] ?? '이미지를 표시할 수 없습니다.';
        return WidgetSpan(
          child: url == null
              ? Text(alt)
              : Image(
                  image: CachedNetworkImageProvider(url),
                  fit: BoxFit.contain,
                  semanticLabel: alt,
                  errorBuilder: (_, _, _) => Text(alt),
                ),
        );
      case 'a':
        return WidgetSpan(child: _link(node.text, node.attributes['href']));
      case 'video':
      case 'audio':
      case 'iframe':
        return WidgetSpan(
          child: _link(
            node.attributes['title'] ?? (tag == 'audio' ? '오디오 열기' : '동영상 열기'),
            node.attributes['src'] ??
                node.querySelector('source')?.attributes['src'],
          ),
        );
      case 'hr':
        return const WidgetSpan(child: Divider());
      case 'strong':
      case 'b':
      case 'th':
        style = style.copyWith(fontWeight: FontWeight.bold);
      case 'em':
      case 'i':
        style = style.copyWith(fontStyle: FontStyle.italic);
      case 'u':
        style = style.copyWith(decoration: TextDecoration.underline);
      case 's':
      case 'strike':
        style = style.copyWith(decoration: TextDecoration.lineThrough);
      case 'code':
      case 'pre':
        style = style.copyWith(fontFamily: 'monospace');
    }
    final block = {
      'p',
      'div',
      'li',
      'tr',
      'pre',
      'blockquote',
      'h1',
      'h2',
      'h3',
      'h4',
      'h5',
      'h6',
    }.contains(tag);
    return TextSpan(
      style: style,
      children: [
        if (tag == 'li')
          TextSpan(
            text: node.parent?.localName == 'ol'
                ? '${node.parent!.children.indexOf(node) + 1}. '
                : '• ',
          ),
        for (final child in node.nodes) _span(child, style),
        if (tag == 'td' || tag == 'th') const TextSpan(text: '  '),
        if (block) const TextSpan(text: '\n'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final nodes = parse(html).body?.nodes ?? [];
    final style = DefaultTextStyle.of(context).style;
    return Text.rich(
      TextSpan(children: [for (final node in nodes) _span(node, style)]),
    );
  }
}
