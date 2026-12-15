// Synthetic entry point, installed only in the disposable offline API 30 guest.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:synchronized/synchronized.dart';

const side = String.fromEnvironment('PROBE_SIDE');
const legacyUrl = 'https://cache.invalid/legacy';
const freshUrl = 'https://cache.invalid/fresh';
final expiry = DateTime.utc(2035);
const marker = 'U9_SQLITE';
void require(bool ok, String check) {
  if (!ok) throw StateError(check);
}

Future<void> exercise(Database db) async {
  await db.execute('CREATE TABLE writes (id INTEGER PRIMARY KEY, tag TEXT)');
  for (final end in ['END', 'END TRANSACTION']) {
    await db.execute('BEGIN');
    await db.execute('INSERT INTO writes(tag) VALUES (?)', ['raw $end']);
    await db.execute(end);
    await db.insert('writes', {'tag': 'after raw $end'});
    final batch = db.batch()
      ..execute('BEGIN')
      ..insert('writes', {'tag': 'batch $end'})
      ..execute(end);
    require((await batch.apply()).length == 3, 'batch');
    await db.insert('writes', {'tag': 'after batch $end'});
  }
  final lock = Lock();
  await Future.wait([
    for (var n = 0; n < 3; n++)
      lock.synchronized(() async {
        require(
          Sqflite.firstIntValue(
                await db.rawQuery('SELECT COUNT(*) FROM writes'),
              ) ==
              8 + n,
          'serialization',
        );
        await db.insert('writes', {'tag': 'serial $n'});
      }),
  ]);
  final rollback = Object();
  try {
    await db.transaction((txn) async {
      await txn.insert('writes', {'tag': 'discard'});
      await txn.delete('cacheObject');
      require((await txn.query('cacheObject')).isEmpty, 'transaction');
      throw rollback;
    });
  } catch (e) {
    if (!identical(e, rollback)) rethrow;
  }
}

Future<void> verify(
  CacheObjectProvider provider,
  String url,
  int id,
  String name,
  int? length,
  Directory dir,
) async {
  final row = await provider.get(url);
  require(
    row != null &&
        row.id == id &&
        row.url == url &&
        row.key == url &&
        row.relativePath == name &&
        row.length == length,
    'row $name',
  );
  require(
    await File('${dir.path}/$name').readAsString() == name,
    'bytes $name',
  );
}

Future<List<Object?>> indexes(Database db) async {
  final rows = await db.rawQuery('PRAGMA index_list(cacheObject)');
  return [
    for (final row in rows)
      [
        row['name'],
        row['unique'],
        (await db.rawQuery('PRAGMA index_info("${row['name']}")'))
            .map((e) => e['name'])
            .toList(),
      ],
  ];
}

Future<void> probe() async {
  final dir = await getApplicationSupportDirectory();
  final state = File('${dir.path}/probe-state');
  final phase = await state.exists()
      ? int.parse(await state.readAsString())
      : 0;
  require(
    phase >= 0 && phase < 4 && side == (phase == 1 ? 'candidate' : 'previous'),
    'side',
  );
  final old = File('${await getDatabasesPath()}/legacy.db');
  final target = File('${dir.path}/legacy.db');
  final saved = File('${dir.path}/fresh-index');
  final fresh = CacheObjectProvider(databaseName: 'fresh');
  require(await fresh.open(), 'fresh open');
  final f = fresh.db!;
  require(await f.getVersion() == 3 && f.path == '${dir.path}/fresh.db', 'v3');
  final index = jsonEncode(await indexes(f));
  if (phase == 0) {
    require(!await old.exists() && !await target.exists(), 'empty');
    final db = await openDatabase(
      old.path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE cacheObject (_id INTEGER PRIMARY KEY, url TEXT, relativePath TEXT, eTag TEXT, validTill INTEGER, touched INTEGER)',
        );
      },
    );
    await db.insert('cacheObject', {
      '_id': 41,
      'url': legacyUrl,
      'relativePath': 'legacy',
      'validTill': expiry.millisecondsSinceEpoch,
      'touched': 1,
    });
    require(await db.getVersion() == 1, 'legacy version');
    await db.close();
    await File('${dir.path}/legacy').writeAsString('legacy', flush: true);
    await File('${dir.path}/fresh').writeAsString('fresh', flush: true);
    await fresh.insert(
      CacheObject(
        freshUrl,
        relativePath: 'fresh',
        length: 5,
        validTill: expiry,
      ),
    );
    await saved.writeAsString(index, flush: true);
  }
  require(index == await saved.readAsString(), 'fresh index drift');
  if (phase <= 1) await verify(fresh, freshUrl, 1, 'fresh', 5, dir);
  if (phase > 0) {
    require(
      (await old.exists()) == (phase == 1) &&
          (await target.exists()) == (phase != 1),
      'source',
    );
    final legacy = CacheObjectProvider(databaseName: 'legacy');
    require(await legacy.open(), 'open');
    final db = legacy.db!;
    require(
      db.path == target.path &&
          await db.getVersion() == 3 &&
          !await old.exists() &&
          await target.exists(),
      'migration',
    );
    final columns = (await db.rawQuery('PRAGMA table_info(cacheObject)'))
        .map((e) => e['name'])
        .join(',');
    require(
      columns == '_id,url,relativePath,eTag,validTill,touched,key,length',
      'columns',
    );
    final migrated = jsonEncode(await indexes(db));
    require(
      migrated == '[["cacheObjectkey",0,["key"]]]',
      'migrated index $migrated',
    );
    await verify(legacy, legacyUrl, 41, 'legacy', null, dir);
    const added = 'https://cache.invalid/new';
    if (phase == 1) {
      final created = CacheObjectProvider(databaseName: 'candidateFresh');
      require(
        await created.open() && jsonEncode(await indexes(created.db!)) == index,
        'candidate create',
      );
      await created.close();
      await File('${dir.path}/edited').writeAsString('edited', flush: true);
      await File('${dir.path}/new').writeAsString('new', flush: true);
      require(
        await fresh.update(
              CacheObject(
                freshUrl,
                id: 1,
                relativePath: 'edited',
                length: 6,
                validTill: expiry,
              ),
            ) ==
            1,
        'edit',
      );
      await legacy.insert(
        CacheObject(added, relativePath: 'new', length: 3, validTill: expiry),
      );
      await exercise(db);
    }
    await verify(fresh, freshUrl, 1, 'edited', 6, dir);
    await verify(legacy, legacyUrl, 41, 'legacy', null, dir);
    await verify(legacy, added, 42, 'new', 3, dir);
    require((await legacy.getAllObjects()).length == 2, 'count');
    final writes = (await db.query(
      'writes',
      orderBy: 'id',
    )).map((e) => e['tag']).toList();
    final expected = [
      for (final end in ['END', 'END TRANSACTION']) ...[
        'raw $end',
        'after raw $end',
        'batch $end',
        'after batch $end',
      ],
      'serial 0',
      'serial 1',
      'serial 2',
    ];
    require(jsonEncode(expected) == jsonEncode(writes), 'commits and rollback');
    print(
      '$marker SQL $phase $columns $migrated ${jsonEncode(writes)} 41:legacy:null 42:new:3 1:edited:6',
    );
    await legacy.close();
  }
  require((await fresh.getAllObjects()).length == 1, 'fresh count');
  await fresh.close();
  await state.writeAsString('${phase + 1}', flush: true);
  print('$marker PASS $phase $side $pid fresh=$index');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await probe();
  } catch (e, s) {
    print('$marker FAIL $e $s');
  }
}
