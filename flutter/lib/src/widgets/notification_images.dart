import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;

String? notificationImageUrl(String? source, List<dynamic>? uploads) {
  if (source == null) return null;
  final index = int.tryParse(source);
  if (index != null) {
    if (uploads == null || index < 0 || index >= uploads.length || uploads[index] is! String) return null;
    source = uploads[index] as String;
  }
  final uri = Uri.tryParse(source);
  return uri != null && uri.host.isNotEmpty && {'http','https'}.contains(uri.scheme) ? source : null;
}

class NotificationImages extends StatelessWidget {
  const NotificationImages(this.paragraph, this.uploads, {super.key});
  final dom.Element paragraph;
  final List<dynamic>? uploads;

  @override
  Widget build(BuildContext context) => Column(children: [
    for (final img in paragraph.getElementsByTagName('img'))
      if (notificationImageUrl(img.attributes['src'], uploads) case final url?)
        Image(image: CachedNetworkImageProvider(url), fit: BoxFit.cover,
          semanticLabel: img.attributes['alt'])
      else
        Text(img.attributes['alt'] ?? '이미지를 표시할 수 없습니다.'),
  ]);
}
