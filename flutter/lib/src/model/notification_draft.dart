import 'dart:typed_data';

import 'package:html/parser.dart';
import 'package:sdb_trainer/src/model/notification.dart';

// Upload order follows the final DOM after edits, undo, drag or removal.
class NotificationImage {
  const NotificationImage(this.name, this.mimeType, this.bytes);
  final String name;
  final String mimeType;
  final Uint8List bytes;
}

class NotificationDraft {
  NotificationDraft._(this.notification, this.files);
  final Notification notification;
  final List<NotificationImage> files;

  factory NotificationDraft.fromHtml(String title, String html) {
    final document = parse(html);
    final files = <NotificationImage>[];
    for (final image in document.getElementsByTagName('img')) {
      final src = image.attributes['src'] ?? '';
      if (!src.startsWith('data:')) continue;
      final data = UriData.parse(src);
      if (!data.isBase64 ||
          !const {
            'image/jpeg',
            'image/png',
            'image/gif',
            'image/webp',
          }.contains(data.mimeType)) {
        throw const FormatException('Unsupported inline image');
      }
      final number = files.length;
      final bytes = data.contentAsBytes();
      if (bytes.isEmpty) throw const FormatException('Empty inline image');
      final extension = data.mimeType.split('/').last;
      files.add(
        NotificationImage('image-$number.$extension', data.mimeType, bytes),
      );
      image.attributes['src'] = number.toString();
    }
    return NotificationDraft._(
      Notification(
        title: title,
        content: Content(html: document.outerHtml),
        images: [],
        ispopup: true,
      ),
      List.unmodifiable(files),
    );
  }
}

/// The server may have committed a dispatched write without returning a usable result.
class UnconfirmedNoticeWrite implements Exception {
  const UnconfirmedNoticeWrite();
}

class NotificationSubmission {
  NotificationSubmission({required this.create, required this.upload, this.cancelUpload});
  final Future<int> Function(Notification) create;
  final Future<void> Function(int, List<NotificationImage>) upload;
  final void Function()? cancelUpload;
  bool needsInspection = false;
  bool _canceled = false;
  int? createdId;

  void cancel() {
    _canceled = true;
    cancelUpload?.call();
  }

  NotificationDraft? _draft;
  Future<void>? _operation;
  bool complete = false;

  void inspect(NotificationList records) {
    final draft = _draft;
    if (!needsInspection || draft == null || createdId == null || _canceled) return;
    for (final notice in records.notifications) {
      if (notice.id != createdId || notice.title != draft.notification.title ||
          notice.content.html != draft.notification.content.html) {
        continue;
      }
      final images = notice.images;
      if (images != null && images.length == draft.files.length &&
          images.toSet().length == images.length && images.every((image) => image is String && image.isNotEmpty)) {
        complete = true;
        needsInspection = false;
      }
      return;
    }
  }

  Future<void> submit(NotificationDraft draft) {
    if (_canceled || needsInspection) return Future.error(const UnconfirmedNoticeWrite());
    if (complete) return Future.value();
    return _operation ??= _send(_draft ?? draft).onError<UnconfirmedNoticeWrite>((error, stack) {
      needsInspection = true;
      Error.throwWithStackTrace(error, stack);
    }).whenComplete(() {
      _operation = null;
    });
  }

  Future<void> _send(NotificationDraft draft) async {
    if (createdId == null) {
      final id = await create(draft.notification);
      if (id <= 0) throw const UnconfirmedNoticeWrite();
      createdId = id;
      _draft = draft;
    }
    if (_canceled) throw const UnconfirmedNoticeWrite();
    if (draft.files.isNotEmpty) await upload(createdId!, draft.files);
    if (_canceled) throw const UnconfirmedNoticeWrite();
    complete = true;
  }
}
