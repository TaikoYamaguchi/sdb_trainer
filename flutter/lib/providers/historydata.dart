import 'dart:async';
import 'dart:convert';
import 'package:sdb_trainer/src/utils/app_storage.dart';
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

  dynamic _rows(HistorydataProvider provider) => switch (this) {
      own => provider.historydata,
      all => provider.historydataAll,
      friends => provider.historydataFriends,
      profile => provider.historydataUserEmail,
      change => provider.historydataAllforChange,
    };

  history.SDBdata? record(HistorydataProvider provider, int id, String email) {
    final rows = _rows(provider);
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

/// Separate feeds normally decode independent records. When an object was
/// shared, retain every possible source until the submitter can identify it.
class StatisticsHistoryOrigin {
  final HistorydataProvider provider;
  final int id;
  final String email;
  final Map<StatisticsHistoryFeed, history.SDBdata> _sources;

  StatisticsHistoryOrigin._(this.provider, this.id, this.email, this._sources);

  static StatisticsHistoryOrigin? capture(HistorydataProvider provider, int id, String email,
      bool Function(history.SDBdata) presented) {
    final sources = <StatisticsHistoryFeed, history.SDBdata>{};
    for (final feed in StatisticsHistoryFeed.values) {
      final row = feed.record(provider, id, email);
      if (row != null && presented(row)) sources[feed] = row;
    }
    return sources.isEmpty ? null : StatisticsHistoryOrigin._(provider, id, email, sources);
  }

  StatisticsHistoryFeed get feed => _sources.keys.first;

  bool get current => _sources.length == 1 ||
      _sources.entries.every((entry) => identical(entry.key.record(provider, id, email), entry.value));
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
  bool onlyRejections = true;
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

// An exercise edit and a deletion both replace the full exercise list. Reserve
// the record while deleting so an older PATCH cannot arrive after the deletion.
class _PendingDeletion {
  final HistorydataProvider provider;
  final List<history.Exercises> opening;
  final history.Exercises original;
  final settled = Completer<bool>();
  List<history.Exercises>? remaining;

  _PendingDeletion(this.provider, this.opening, this.original);

  bool matchesSurvivors(List<history.Exercises> current) {
    final expected = remaining;
    if (expected == null || expected.isEmpty || current.length != expected.length) return false;
    final seen = <history.Exercises>{};
    for (final item in expected) {
      final match = resolveStatisticsExercise(item, expected, current);
      if (match == null || !seen.add(match)) return false;
    }
    return true;
  }
}

final _deletions = <_EditKey, _PendingDeletion>{};

class _DeletionSelection {
  final List<history.SDBdataList> feeds = [];
  final survivors = <history.SDBdata, List<history.Exercises>>{};
  final List<history.Exercises> wire;

  _DeletionSelection(this.wire);

  static _DeletionSelection? resolve(HistorydataProvider provider, _EditKey key,
      StatisticsHistoryFeed source, List<history.Exercises> opening,
      history.Exercises original) {
    final (epoch, email, id) = key;
    if (!HistorydataProvider._live(provider, epoch)) return null;
    final row = source.record(provider, id, email);
    if (row == null) return null;
    final current = row.exercises;
    final selected = resolveStatisticsExercise(original, opening, current);
    if (selected == null || (current.length == 1 && opening.length != 1)) return null;
    final result = _DeletionSelection([
      for (final item in current)
        if (!identical(item, selected)) copyStatisticsExercise(item),
    ]);
    for (final feed in StatisticsHistoryFeed.values) {
      final rows = feed._rows(provider);
      if (rows is! history.SDBdataList) continue;
      final matches = rows.sdbdatas.where((entry) => entry.id == id && entry.user_email == email);
      if (matches.isEmpty) continue;
      final entry = matches.singleOrNull;
      if (entry == null || entry.exercises.length != current.length) return null;
      result.feeds.add(rows);
      if (result.survivors.containsKey(entry)) continue;
      final matched = <history.Exercises>{};
      history.Exercises? remove;
      for (final item in current) {
        final equivalent = resolveStatisticsExercise(item, current, entry.exercises);
        if (equivalent == null || !matched.add(equivalent)) return null;
        if (identical(item, selected)) remove = equivalent;
      }
      result.survivors[entry] = [
        for (final item in entry.exercises)
          if (!identical(remove, item)) item,
      ];
    }
    return result;
  }

  void apply(HistorydataProvider provider) {
    if (wire.isEmpty) {
      for (final rows in feeds) {
        rows.sdbdatas.removeWhere(survivors.containsKey);
      }
    } else {
      survivors.forEach((row, remaining) => row.exercises = remaining);
    }
    provider.notifyListeners();
  }
}

enum StatisticsDeletionResult { partial, finalRecord, rejected, unresolved }

Future<StatisticsDeletionResult> submitStatisticsDeletion({
  required HistorydataProvider provider,
  required int epoch,
  required String email,
  required int id,
  required StatisticsHistoryFeed source,
  required List<history.Exercises> opening,
  required history.Exercises original,
  required bool Function() ownsIntent,
  StatisticsHistoryOrigin? origin,
}) async {
  final key = (epoch, email, id);
  if (_deletions.containsKey(key) || !ownsIntent()) return StatisticsDeletionResult.unresolved;
  _DeletionSelection? resolve() {
    if (origin != null && (!identical(origin.provider, provider) || !origin.current)) return null;
    return _DeletionSelection.resolve(provider, key, source, opening, original);
  }
  var selection = resolve();
  if (selection == null) return StatisticsDeletionResult.unresolved;
  final finalIntent = selection.wire.isEmpty;
  final pending = _deletions[key] = _PendingDeletion(provider, opening, original);
  var accepted = false;
  try {
    final editing = _exerciseEdits[key];
    if (editing != null) {
      final recipients = await editing.published.future;
      if ((!recipients.contains(provider) && !editing.onlyRejections) || !ownsIntent()) {
        return StatisticsDeletionResult.unresolved;
      }
    }
    String? bearer;
    if (finalIntent) {
      final storedEmail = await appStorage.read(key: 'sdb_email');
      bearer = await appStorage.read(key: 'sdb_token');
      if (storedEmail != email || bearer == null || bearer.isEmpty) {
        return StatisticsDeletionResult.unresolved;
      }
    }
    if (!ownsIntent()) return StatisticsDeletionResult.unresolved;
    selection = resolve();
    if (selection == null || selection.wire.isEmpty != finalIntent) {
      return StatisticsDeletionResult.unresolved;
    }
    pending.remaining = selection.wire;
    for (final read in provider._historyReads) {
      final previous = read.deletions[key];
      if (previous != null) {
        read.priorRemovals.putIfAbsent(key, () => []).add(previous);
      }
      read.deletions[key] = pending;
      if (read.confirmedEdits.containsKey(key)) read.confirmedEdits[key] = selection.wire;
    }
    selection.apply(provider);
    if (!ownsIntent() || !HistorydataProvider._live(provider, epoch)) return StatisticsDeletionResult.unresolved;
    final reply = finalIntent
        ? await HistoryDelete(history_id: id, bearer: bearer).deleteHistory()
        : await HistoryExercisesEdit(history_id: id, user_email: email,
              exercises: selection.wire).patchHistoryExercises();
    if (!HistorydataProvider._live(provider, epoch)) return StatisticsDeletionResult.unresolved;
    if (reply['user_email'] == null) return StatisticsDeletionResult.rejected;
    accepted = reply['user_email'] == email && (reply['id'] == null || reply['id'] == id);
    if (!accepted) return StatisticsDeletionResult.unresolved;
    return finalIntent ? StatisticsDeletionResult.finalRecord : StatisticsDeletionResult.partial;
  } finally {
    _deletions.remove(key);
    pending.settled.complete(accepted);
  }
}

Future<StatisticsEditResult> submitStatisticsEdit(
  HistorydataProvider provider, int epoch, HistoryExercisesEdit edit, {
  StatisticsHistoryFeed? source,
  bool Function()? ownsIntent,
}) async {
  final key = (epoch, edit.user_email, edit.history_id);
  final deleting = _deletions[key];
  if (deleting != null) {
    final row = source?.record(provider, edit.history_id, edit.user_email);
    if (row == null || !deleting.matchesSurvivors(row.exercises) ||
        !deleting.matchesSurvivors(edit.exercises)) {
      return StatisticsEditResult.unresolved;
    }
    final before = jsonEncode(row.exercises);
    final slots = row.exercises.map(_statisticsExerciseSlot).toList();
    if (!await deleting.settled.future || _deletions.containsKey(key) ||
        !HistorydataProvider._live(provider, epoch) || ownsIntent?.call() != true) {
      return StatisticsEditResult.unresolved;
    }
    final current = source?.record(provider, edit.history_id, edit.user_email)?.exercises;
    if (current == null || current.length != slots.length || before != jsonEncode(current)) {
      return StatisticsEditResult.unresolved;
    }
    for (var i = 0; i < slots.length; i++) {
      if (!identical(slots[i], _statisticsExerciseSlot(current[i]))) return StatisticsEditResult.unresolved;
    }
  }
  final group = _exerciseEdits.putIfAbsent(key, () => _ExerciseEdits(key));
  group.outstanding++;
  group.generation++;
  late final Map<String, dynamic> reply;
  try {
    reply = await edit.patchHistoryExercises();
    if (reply['user_email'] != null) group.onlyRejections = false;
    if (reply['user_email'] == edit.user_email &&
        (reply['id'] == null || reply['id'] == edit.history_id)) {
      group.accepted++;
      group.acknowledged = edit.exercises;
      group.owners.add(provider);
    }
  } catch (_) {
    group.onlyRejections = false;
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

// A read carries only the deletions whose write interval it intersected. A
// later, independent refresh may legitimately show a changed record.
class _HistoryRead {
  final StatisticsHistoryFeed feed;
  final deletions = <_EditKey, _PendingDeletion>{};
  final priorRemovals = <_EditKey, List<_PendingDeletion>>{};
  bool newerFullRead = false;
  bool supersededByWorkout = false;
  final newerPageRows = <_EditKey>{};
  final appendedRows = <_EditKey>{};
  final confirmedEdits = <_EditKey, List<history.Exercises>>{};

  _HistoryRead(this.feed);

  void reconcile(HistorydataProvider provider, history.SDBdataList incoming, {required bool append}) {
    for (final MapEntry(:key, value: deletion) in deletions.entries) {
      final (_, email, id) = key;
      final current = feed.record(provider, id, email);
      bool matches(history.SDBdata row) => row.id == id && row.user_email == email;
      if (newerFullRead || newerPageRows.contains(key)) {
        final index = incoming.sdbdatas.indexWhere(matches);
        incoming.sdbdatas.removeWhere(matches);
        if (!append && current != null) {
          incoming.sdbdatas.insert(index < 0 ? incoming.sdbdatas.length : index, current);
        }
        continue;
      }
      final remaining = deletion.remaining!;
      if (remaining.isEmpty || (append && current != null)) {
        incoming.sdbdatas.removeWhere(matches);
        continue;
      }
      final matchesInRead = incoming.sdbdatas.where(matches).toList();
      if (!append && matchesInRead.isEmpty && current != null) {
        incoming.sdbdatas.add(current);
      }
      for (final row in matchesInRead) {
        final edited = confirmedEdits[key];
        if (edited != null) {
          row.exercises = edited.map(copyStatisticsExercise).toList();
          continue;
        }
        if (current != null) {
          // Existing feed owns its submitted sibling values, order and any
          // subsequent edits. The read still supplies other record fields.
          row.exercises = current.exercises.map(copyStatisticsExercise).toList();
          continue;
        }
        for (final change in [...?priorRemovals[key], deletion]) {
          final removed = resolveStatisticsExercise(change.original, change.opening, row.exercises);
          if (removed != null) {
            row.exercises = row.exercises.where((e) => !identical(e, removed)).toList();
          }
        }
        if (!deletion.matchesSurvivors(row.exercises)) incoming.sdbdatas.remove(row);
      }
    }
  }
}

/// A filtered page can contain only a record removed while it was being
/// loaded. Advance using the raw backend cursor until the list can progress.
Future<({history.SDBdataList rows, int? cursor, bool hasMore})?> loadHistoryPage(HistorydataProvider provider, int cursor,
    bool Function() eligible) async {
  final epoch = AccountSessions.platform.epoch;
  while (eligible() && HistorydataProvider._live(provider, epoch)) {
    int? next;
    history.SDBdataList? page;
    final request = HistorydataPagination(final_history_id: cursor).loadSDBdataPagination().then((raw) {
      next = raw.sdbdatas.lastOrNull?.id;
      return raw;
    });
    final published = await provider._readHistory(StatisticsHistoryFeed.all, request, (rows) {
      final loaded = provider.historydataAll;
      if (loaded is! history.SDBdataList) return;
      final existing = {for (final row in loaded.sdbdatas) (row.user_email, row.id)};
      rows.sdbdatas.removeWhere((row) => !existing.add((row.user_email, row.id)));
      page = rows;
      if (rows.sdbdatas.isNotEmpty) provider.addHistorydataPage(rows);
    }, append: true, eligible: eligible);
    if (!published || page == null) return null;
    if (next == null || next! >= cursor) return (rows: page!, cursor: next, hasMore: false);
    if (page!.sdbdatas.any((row) => row.isVisible == true)) {
      return (rows: page!, cursor: next, hasMore: true);
    }
    cursor = next!;
  }
  return null;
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

  final _historyReads = <_HistoryRead>[];
  int _profileQuery = 0;

  Future<bool> _readHistory(StatisticsHistoryFeed feed, Future<history.SDBdataList> request,
      void Function(history.SDBdataList) publish, {bool append = false, bool Function()? eligible,
      Future<bool> Function()? confirmOwner}) async {
    final epoch = sessionEpoch;
    final read = _HistoryRead(feed);
    for (final entry in _deletions.entries) {
      if (identical(entry.value.provider, this) && entry.value.remaining != null) {
        read.deletions[entry.key] = entry.value;
      }
    }
    _historyReads.add(read);
    try {
      final incoming = await request;
      if (confirmOwner != null && !await confirmOwner()) return false;
      if (!accepts(epoch) || eligible?.call() == false) return false;
      // A newer full snapshot containing a completed workout is authoritative
      // for this feed. An older response must not remove that workout again.
      if (!append && (read.supersededByWorkout || (confirmOwner != null && read.newerFullRead))) return false;
      final incomingIds = {for (final row in incoming.sdbdatas) (epoch, row.user_email, row.id)};
      read.reconcile(this, incoming, append: append);
      if (!append && confirmOwner != null && read.appendedRows.isNotEmpty) {
        final loaded = feed._rows(this);
        if (loaded is history.SDBdataList) {
          final later = {for (final row in loaded.sdbdatas)
            if (read.appendedRows.contains((epoch, row.user_email, row.id))) (row.user_email, row.id): row};
          for (var i = 0; i < incoming.sdbdatas.length; i++) {
            final row = incoming.sdbdatas[i];
            final replacement = later.remove((row.user_email, row.id));
            if (replacement != null) incoming.sdbdatas[i] = replacement;
          }
          incoming.sdbdatas.addAll(later.values);
        }
      }
      for (final earlier in _historyReads) {
        if (identical(earlier, read)) break;
        if (earlier.feed == feed) {
          if (append) {
            earlier.newerPageRows.addAll(incomingIds);
          } else {
            earlier.newerFullRead = true;
            if (confirmOwner != null) earlier.supersededByWorkout = true;
          }
        }
      }
      publish(incoming);
      if (append && feed._rows(this) is history.SDBdataList) {
        // The page publisher removes duplicate IDs. Only rows it actually
        // appended should displace values from an overlapping full response.
        final added = {for (final row in incoming.sdbdatas) (epoch, row.user_email, row.id)};
        for (final earlier in _historyReads) {
          if (identical(earlier, read)) break;
          if (earlier.feed == feed) earlier.appendedRows.addAll(added);
        }
      }
      return true;
    } finally {
      _historyReads.remove(read);
    }
  }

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
    for (final read in provider._historyReads) {
      if (read.deletions.containsKey(key)) read.confirmedEdits[key] = exercises;
    }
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

  dynamic getdata() => _loadOwn(confirmOwner: WorkoutRefresh.current(this)?.confirmOwner);

  Future<bool> _loadOwn({Future<bool> Function()? confirmOwner}) async {
    return _readHistory(StatisticsHistoryFeed.own, ExerciseService.loadSDBdata(), (value) {
      _historydata = value;
      notifyListeners();
    }, confirmOwner: confirmOwner).catchError((Object _) => false);
  }

  dynamic getHistorydataAll() => _loadAll(confirmOwner: WorkoutRefresh.current(this)?.confirmOwner);

  Future<bool> _loadAll({Future<bool> Function()? confirmOwner}) {
    final epoch = sessionEpoch;
    final binding = WidgetsFlutterBinding.ensureInitialized();
    return _readHistory(StatisticsHistoryFeed.all, HistorydataAll.loadSDBdataAll(), (value) {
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
    }, confirmOwner: confirmOwner).catchError((Object _) => false);
  }

  dynamic getHistorydataAllforChange() async {
    await _readHistory(StatisticsHistoryFeed.change, HistorydataAllGetforChange.loadSDBdataAllchange(), (value) {
      _historydataAllforChange = value;
      notifyListeners();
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
    _readHistory(StatisticsHistoryFeed.friends, HistorydataFriends().loadSDBdataFriends(), (value) {
      _historydataFriends = value;
      notifyListeners();
    });
  }

  dynamic getUserEmailHistorydata(dynamic userEmail) {
    final query = ++_profileQuery;
    _historydataUserEmail = [];
    _readHistory(StatisticsHistoryFeed.profile, HistorydataUserEmail(user_email: userEmail)
        .loadSDBdataUserEmail(), (value) {
      _historydataUserEmail = value;
      notifyListeners();
    }, eligible: () => query == _profileQuery);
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

extension FinishedHistoryRefresh on HistorydataProvider {
  Future<void> refreshAfterFinish(Future<bool> Function() confirmOwner) async {
    final scope = WorkoutRefresh(this, confirmOwner);
    await Future.wait([scope.read(getdata), scope.read(getHistorydataAll)]);
  }
}
