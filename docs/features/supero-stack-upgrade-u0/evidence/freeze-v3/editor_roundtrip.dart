import 'dart:convert';
import 'dart:io';

import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:html/parser.dart' as html;
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';

// Synthetic local markup; compare the DOM values used by the notification UI.
void main() {
  final cases = <String, (String, String, String?)>{
    'bold': ('<p><strong>공지</strong></p>', 'strong,b', null),
    'link': ('<p><a href="https://example.invalid/doc">link</a></p>', 'a', 'href'),
    'table': ('<table><tbody><tr><td>A</td><td>B</td></tr></tbody></table>', 'td', null),
    'indexedImages': ('<p><img src="0"><img src="1"></p>', 'img', 'src'),
    'inlineImage': ('<p><img src="data:image/png;base64,AA=="></p>', 'img', 'src'),
    'video': ('<video src="https://example.invalid/clip"></video>', 'video', 'src'),
    'code': ('<pre><code>example</code></pre>', 'pre', null),
  };
  final rows = <Map<String, Object?>>[];
  for (final entry in cases.entries) {
    final (input, selector, attribute) = entry.value;
    final delta = HtmlToDelta().convert(input);
    final output = QuillDeltaToHtmlConverter(delta.toJson()).convert();
    List<String?> values(String markup) => html.parse(markup)
        .querySelectorAll(selector)
        .map((element) => attribute == null ? element.text : element.attributes[attribute])
        .toList();
    final expected = values(input);
    final actual = values(output);
    rows.add({'case': entry.key, 'input': input, 'output': output,
      'expected': expected, 'actual': actual,
      'preserved': expected.isNotEmpty && jsonEncode(expected) == jsonEncode(actual)});
  }
  print(const JsonEncoder.withIndent('  ').convert(rows));
  if (rows.any((row) => row['preserved'] != true)) exitCode = 1;
}
