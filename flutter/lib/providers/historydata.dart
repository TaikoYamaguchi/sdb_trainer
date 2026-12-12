import 'dart:async';
import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/model/historydata.dart' as history;
import 'package:sdb_trainer/src/model/workoutdata.dart' show Sets;
import 'package:sdb_trainer/src/utils/account_upload.dart';
import 'package:sdb_trainer/providers/account_data_notifier.dart';
import 'package:flutter/widgets.dart';
import 'package:sdb_trainer/repository/history_repository.dart';
import 'package:sdb_trainer/repository/comment_repository.dart';
import 'package:cached_network_image/cached_network_image.dart';

enum StatisticsHistoryFeed {
  own, all, friends, profile, change;

  history.SDBdata? record(HistorydataProvider provider, int id, String email) {
    final rows = switch (this) {
      own => provider.historydata,
      all => provider.historydataAll,
      friends => provider.historydataFriends,
      profile => provider.historydataUserEmail,
      change => provider.historydataAllforChange,
    };
    if (rows is! history.SDBdataList) return null;
    return rows.sdbdatas.where((row) => row.id == id && row.user_email == email).singleOrNull;
  }

  static StatisticsHistoryFeed? presenting(HistorydataProvider provider, int id,
      String email, List<history.Exercises> presented) {
    StatisticsHistoryFeed? first;
    for (final feed in values) {
      final row = feed.record(provider, id, email);
      if (row == null) continue;
      if (identical(row.exercises, presented)) return feed;
      first ??= feed;
    }
    return first;
  }
}

typedef _EditKey = (int, String, int);
final _exerciseEdits = <_EditKey, _ExerciseEdits>{};

// Track slots through locally acknowledged copies, including repeated exercise
// names. A separately fetched record has no comparable server-side slot ID.
final _exerciseSlots = Expando<Object>();
Object _statisticsExerciseSlot(history.Exercises exercise) =>
    _exerciseSlots[exercise] ??= Object();

/// Locate a slot after local publication or a scoped reload. A server reload
/// supplies fresh objects and no slot IDs, so repeated signatures stay unresolved.
history.Exercises? resolveStatisticsExercise(history.Exercises original,
    List<history.Exercises> source, List<history.Exercises> current) {
  final slot = _statisticsExerciseSlot(original);
  final retained = current.where((item) => identical(_statisticsExerciseSlot(item), slot));
  if (retained.isNotEmpty) return retained.singleOrNull;

  bool sameExercise(history.Exercises item) => item.name == original.name &&
      item.date == original.date && item.isCardio == original.isCardio;
  if (source.where(sameExercise).length != 1) return null;
  return current.where(sameExercise).singleOrNull;
}

history.Exercises copyStatisticsExercise(history.Exercises source, {history.Exercises? values}) {
  final value = values ?? source;
  final copy = history.Exercises(
    name: value.name,
    sets: value.sets.map((set) => Sets(index: set.index, weight: set.weight,
        reps: set.reps, ischecked: set.ischecked)).toList(),
    onerm: value.onerm, goal: value.goal, date: value.date, isCardio: value.isCardio,
  );
  _exerciseSlots[copy] = _statisticsExerciseSlot(source);
  return copy;
}

/// Concurrent full-list PATCHes have no server revision. Once their replies
/// arrive, only a scoped read can determine which list is authoritative.
class _ExerciseEdits {
  final _EditKey key;
  final published = Completer<Set<HistorydataProvider>>();
  final owners = <HistorydataProvider>{};
  int outstanding = 0;
  int generation = 0;
  int accepted = 0;
  int uncertain = 0;
  List<history.Exercises>? acknowledged;

  _ExerciseEdits(this.key);

  Future<void> settle() async {
    if (--outstanding != 0) return;
    final version = generation;
    final (epoch, email, id) = key;
    var exercises = acknowledged;
    if (accepted > 0 && accepted + uncertain > 1 &&
        owners.any((owner) => HistorydataProvider._live(owner, epoch))) {
      exercises = null;
      try {
        final rows = await HistorydataUserEmail(user_email: email).loadSDBdataUserEmail();
        exercises = rows.sdbdatas.where((row) =>
            row.id == id && row.user_email == email).singleOrNull?.exercises;
      } catch (_) {
        // A failed read (including dynamic model decoding) cannot establish
        // the order. Settle every waiting writer with the cache untouched.
      }
    }
    if (version != generation) return;
    _exerciseEdits.remove(key);
    final recipients = <HistorydataProvider>{};
    if (exercises != null) {
      for (final owner in owners) {
        if (HistorydataProvider._publishExercises(owner, key, exercises)) {
          recipients.add(owner);
        }
      }
    }
    published.complete(recipients);
  }
}

enum StatisticsEditResult { applied, rejected, unresolved }

Future<StatisticsEditResult> submitStatisticsEdit(
  HistorydataProvider provider, int epoch, HistoryExercisesEdit edit,
) async {
  final key = (epoch, edit.user_email, edit.history_id);
  final group = _exerciseEdits.putIfAbsent(key, () => _ExerciseEdits(key));
  group.outstanding++;
  group.generation++;
  late final Map<String, dynamic> reply;
  try {
    reply = await edit.patchHistoryExercises();
    if (reply['user_email'] == edit.user_email &&
        (reply['id'] == null || reply['id'] == edit.history_id)) {
      group.accepted++;
      group.acknowledged = edit.exercises;
      group.owners.add(provider);
    }
  } catch (_) {
    group.uncertain++;
    rethrow;
  } finally {
    unawaited(group.settle());
  }
  if (!HistorydataProvider._live(provider, epoch)) return StatisticsEditResult.unresolved;
  if (reply['user_email'] == null) return StatisticsEditResult.rejected;
  if (reply['user_email'] != edit.user_email ||
      (reply['id'] != null && reply['id'] != edit.history_id)) {
    return StatisticsEditResult.unresolved;
  }
  final recipients = await group.published.future;
  return recipients.contains(provider) && HistorydataProvider._live(provider, epoch)
      ? StatisticsEditResult.applied : StatisticsEditResult.unresolved;
}

class HistorydataProvider extends AccountDataNotifier {
  dynamic _historydata;
  dynamic _historydataAll;
  dynamic _historydataAllforChange;
  dynamic _historydataFriends;
  dynamic _historydataUserEmail;
  dynamic _commentAll;
  int _isUploaded = 0;
  dynamic get isUploaded => _isUploaded;
  dynamic get historydata => _historydata;
  dynamic get historydataAll => _historydataAll;
  dynamic get historydataAllforChange => _historydataAllforChange;

  dynamic get historydataFriends => _historydataFriends;
  dynamic get historydataUserEmail => _historydataUserEmail;
  dynamic get commentAll => _commentAll;

  static bool _live(HistorydataProvider provider, int epoch) => provider.accepts(epoch);

  static bool _publishExercises(HistorydataProvider provider, _EditKey key,
      List<history.Exercises> exercises) {
    final (epoch, email, id) = key;
    if (!provider.accepts(epoch)) return false;
    final entries = <history.SDBdata>{};
    for (final data in [provider.historydata, provider.historydataAll,
        provider.historydataFriends, provider.historydataUserEmail,
        provider.historydataAllforChange]) {
      if (data is history.SDBdataList) {
        entries.addAll(data.sdbdatas.where((row) => row.id == id && row.user_email == email));
      }
    }
    if (entries.isEmpty) return false;
    for (final entry in entries) {
      entry.exercises = exercises.map(copyStatisticsExercise).toList();
    }
    provider.notifyListeners();
    return true;
  }

  dynamic setUploadStatus(int status) {
    _isUploaded = status;
    notifyListeners();
  }

  dynamic getdata() async {
    final epoch = sessionEpoch;
    return ExerciseService.loadSDBdata().then((value) {
      if (!accepts(epoch)) return false;
      _historydata = value;

      notifyListeners();
      return true;
    }, onError: (Object _) => false);
  }

  dynamic getHistorydataAll() {
    final epoch = sessionEpoch;
    final binding = WidgetsFlutterBinding.ensureInitialized();
    return HistorydataAll.loadSDBdataAll().then((value) {
      if (!accepts(epoch)) return false;
      _historydataAll = value;
      binding.addPostFrameCallback((_) async {
        final context = binding.rootElement;
        if (!accepts(epoch) || context == null) return;
        for (var history in value.sdbdatas) {
          if (history.image?.isNotEmpty == true) {
            for (var image in history.image!) {
              precacheImage(CachedNetworkImageProvider(image), context);
            }
          }
        }
      });
      notifyListeners();
      return true;
    }, onError: (Object _) => false);
  }

  dynamic getHistorydataAllforChange() async {
    final epoch = sessionEpoch;
    await HistorydataAllGetforChange.loadSDBdataAllchange().then((value) {
      if (!accepts(epoch)) return;
      _historydataAllforChange = value;

      notifyListeners();
      return _historydataAllforChange;
    });
  }

  dynamic addHistorydataPage(dynamic historyPage) {
    _historydataAll.sdbdatas.addAll(historyPage.sdbdatas);
    notifyListeners();
  }

  dynamic getCommentAll() {
    final epoch = sessionEpoch;
    return CommentsAll.getCommentsAll().then((value) {
      if (!accepts(epoch)) return false;
      _commentAll = value;
      notifyListeners();
      return true;
    }, onError: (Object _) => false);
  }

  dynamic addCommentAll(dynamic comment) {
    _commentAll.comments.add(comment);
    notifyListeners();
  }

  final _deletingComments = <int, Future<void>>{};

  Future<void> deleteConfirmedComment(history.Comment comment) {
    final id = comment.id;
    if (id == null) throw StateError('Missing comment ID');
    return _deletingComments[id] ??= _deleteComment(id, comment.history_id)
        .whenComplete(() { _deletingComments.remove(id); });
  }

  Future<void> _deleteComment(int id, int historyId) async {
    final epoch = sessionEpoch;
    final owner = await AccountSessions.platform.active();
    if (!accepts(epoch)) return;
    final result = await CommentDelete(comment_id: id, bearer: owner.token).deleteComment();
    if (!accepts(epoch)) return;
    if (result.id != id || result.history_id != historyId) throw const FormatException('Unexpected comment');
    _commentAll?.comments.removeWhere((item) => item.id == id);
    notifyListeners();
    getCommentAll();
    getHistorydataAll();
  }

  dynamic getFriendsHistorydata() {
    final epoch = sessionEpoch;
    HistorydataFriends().loadSDBdataFriends().then((value) {
      if (!accepts(epoch)) return;
      _historydataFriends = value;
      notifyListeners();
    });
  }

  dynamic getUserEmailHistorydata(dynamic userEmail) {
    final epoch = sessionEpoch;
    _historydataUserEmail = [];
    HistorydataUserEmail(user_email: userEmail)
        .loadSDBdataUserEmail()
        .then((value) {
      if (!accepts(epoch)) return;
      _historydataUserEmail = value;
      notifyListeners();
    });
  }

  final _likesInFlight = <int, Future<bool>>{};
  final _unconfirmedLikes = <int, bool>{};

  Future<bool> setHistoryLiked(history.SDBdata entry, String email, bool liked) {
    return _likesInFlight[entry.id] ??= _writeLike(entry, email, liked).whenComplete(() {
      _likesInFlight.remove(entry.id);
    });
  }

  Future<bool> _writeLike(history.SDBdata entry, String email, bool liked) async {
    final epoch = sessionEpoch;
    if (_unconfirmedLikes.containsKey(entry.id)) {
      return _recoverLike(entry, email, epoch);
    }
    if (entry.like.contains(email) == liked) return liked;
    try {
      final reply = await HistoryLike(history_id: entry.id, user_email: email,
          status: liked ? 'append' : 'remove', disorlike: 'like').patchHistoryLike();
      final list = reply['like'];
      if (reply['id'] != entry.id || list is! List || list.contains(email) != liked) {
        throw const FormatException('Unconfirmed like');
      }
      if (accepts(epoch)) _publishLikes(entry, list);
      return liked;
    } catch (error) {
      if (!accepts(epoch) || error is WriteRejected) rethrow;
      _unconfirmedLikes[entry.id] = liked;
      if (await _recoverLike(entry, email, epoch) == liked) return liked;
      rethrow;
    }
  }

  Future<bool> _recoverLike(history.SDBdata entry, String email, int epoch) async {
    final fresh = await HistorydataUserEmail(user_email: entry.user_email).loadSDBdataUserEmail();
    if (!accepts(epoch)) return entry.like.contains(email);
    final actual = fresh.sdbdatas.firstWhere((item) => item.id == entry.id);
    _publishLikes(entry, actual.like);
    final liked = actual.like.contains(email);
    if (liked == _unconfirmedLikes[entry.id]) _unconfirmedLikes.remove(entry.id);
    return liked;
  }

  void _publishLikes(history.SDBdata entry, List<dynamic> likes) {
    final records = <history.SDBdata>{entry};
    for (final collection in [_historydata, _historydataAll, _historydataFriends, _historydataUserEmail]) {
      if (collection is history.SDBdataList) {
        records.addAll(collection.sdbdatas.where((record) => record.id == entry.id));
      }
    }
    final values = List<String>.from(likes);
    for (final record in records) {
      record.like..clear()..addAll(values);
    }
    notifyListeners();
  }

  void acceptComment(history.Comment comment) {
    final list = _commentAll;
    if (list != null && !list.comments.any((item) => item.id == comment.id)) {
      list.comments.add(comment);
      notifyListeners();
    }
  }

  dynamic patchHistoryCommentdata(dynamic historyEntry, dynamic comment) {
    _historydata.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyEntry.id) {
        sdbdata.comment = comment;
        return true;
      } else {
        return false;
      }
    });
    _historydataFriends.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyEntry.id) {
        sdbdata.comment = comment;
        return true;
      } else {
        return false;
      }
    });
    _historydataAll.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyEntry.id) {
        sdbdata.comment = comment;
        return true;
      } else {
        return false;
      }
    });
    try {
      _historydataUserEmail.sdbdatas.indexWhere((sdbdata) {
        if (sdbdata.id == historyEntry.id) {
          sdbdata.comment = comment;
          return true;
        } else {
          return false;
        }
      });
    } catch (_) {
      // Profile history is optional. Publish the changes to the other loaded feeds.
    }

    notifyListeners();
  }

  dynamic patchHistoryExdata(dynamic historyId, dynamic exercises) {
    _historydata.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyId) {
        sdbdata.exercises = exercises;
        return true;
      } else {
        return false;
      }
    });

    _historydataAll.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyId) {
        sdbdata.exercises = exercises;
        return true;
      } else {
        return false;
      }
    });

    notifyListeners();
  }

  dynamic patchHistoryVisible(dynamic historyEntry, bool status) {
    _historydataFriends.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyEntry.id) {
        sdbdata.isVisible = status;
        return true;
      } else {
        return false;
      }
    });
    _historydataAll.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyEntry.id) {
        sdbdata.isVisible = status;
        return true;
      } else {
        return false;
      }
    });

    _historydata.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyEntry.id) {
        sdbdata.isVisible = status;
        return true;
      } else {
        return false;
      }
    });
    try {
      _historydataUserEmail.sdbdatas.indexWhere((sdbdata) {
        if (sdbdata.id == historyEntry.id) {
          sdbdata.isVisible = status;
          return true;
        } else {
          return false;
        }
      });
    } catch (_) {
      // Profile history is optional. Publish the changes to the other loaded feeds.
    }

    notifyListeners();
  }

  dynamic deleteHistorydata(dynamic historyId) {
    _historydataAll.sdbdatas
        .removeAt(_historydataAll.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyId) {
        return true;
      } else {
        return false;
      }
    }));

    _historydata.sdbdatas.removeAt(_historydata.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyId) {
        return true;
      } else {
        return false;
      }
    }));
    notifyListeners();
  }

  dynamic deleteExercisedata(dynamic historyId, dynamic exerciseIndex) {
    _historydataAll
        .sdbdatas[_historydataAll.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyId) {
        return true;
      } else {
        return false;
      }
    })]
        .exercises
        .removeAt(exerciseIndex);

    _historydata
        .sdbdatas[_historydata.sdbdatas.indexWhere((sdbdata) {
      if (sdbdata.id == historyId) {
        return true;
      } else {
        return false;
      }
    })]
        .exercises
        .removeAt(exerciseIndex);
    notifyListeners();
  }
}
