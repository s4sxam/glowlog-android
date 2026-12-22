import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'core_api.g.dart';

typedef Rows = Map<String, String>;

/// Immutable input to a single journal commit. Each row owns one bounded record.
/// A version row is insert-only. Retiring a routine drops its active pointer.
class JournalFrame {
  JournalFrame(this.header, this.plans, this.days, this.checks, this.products);
  final String header;
  final Rows plans, days, checks, products;

  bool sameAs(JournalFrame? other) {
    bool equal(Rows a, Rows b) =>
        a.length == b.length && a.keys.every((key) => a[key] == b[key]);
    return other != null &&
        header == other.header &&
        equal(plans, other.plans) &&
        equal(days, other.days) &&
        equal(checks, other.checks) &&
        equal(products, other.products);
  }
}

abstract interface class JournalStore {
  Future<JournalFrame?> load();
  Future<int> commit(JournalFrame frame);
  Future<void> acknowledge(int revision);
  Future<void> close();
}

/// Only these fixed stages may appear in local support diagnostics. Neither a
/// platform exception nor a SQL statement is safe to present to a user.
enum OpenStage { lease, engine, probe, worker, cipher, schema, history, window }

class JournalOpenFailure extends StateError {
  JournalOpenFailure(this.stage, Object error)
    : category = switch (error) {
        sqlite.SqliteException e => 'DB${e.resultCode}',
        UnsupportedError() => 'UNSUPPORTED',
        ArgumentError() => 'ARG',
        FileSystemException() => 'IO',
        FormatException() => 'FORMAT',
        TypeError() => 'TYPE',
        StateError() => 'STATE',
        _ => 'OTHER',
      },
      super('Journal unavailable');
  final OpenStage stage;
  final String category;
  String get code => 'START_${stage.name.toUpperCase()}_$category';
}

void configureCipher(sqlite.Database db, Uint8List secret) {
  try {
    if (secret.length != 32 || db.select('PRAGMA cipher_version').isEmpty) {
      throw StateError('Cipher unavailable');
    }
    final raw = secret.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
    db.execute('PRAGMA key = "x\'$raw\'"');
    db.select('SELECT count(*) FROM sqlite_master');
    db.execute('PRAGMA foreign_keys = ON');
    db.execute('PRAGMA temp_store = MEMORY');
    db.execute('PRAGMA secure_delete = ON');
    db.execute('PRAGMA journal_mode = WAL');
    db.execute('PRAGMA synchronous = FULL');
    if (db.select('PRAGMA quick_check(1)').single.values.first != 'ok') {
      throw StateError('Journal integrity failure');
    }
  } catch (error) {
    // Redact database errors before they can leave the worker isolate.
    throw JournalOpenFailure(OpenStage.cipher, error);
  } finally {
    secret.fillRange(0, secret.length, 0);
  }
}

QueryExecutor _worker(File file, Uint8List secret) =>
    NativeDatabase.createInBackground(file, setup: (db) => configureCipher(db, secret));

class JournalDatabase extends GeneratedDatabase implements JournalStore {
  JournalDatabase(super.executor);

  static Future<JournalDatabase> encrypted(File file, Uint8List secret) async {
    JournalDatabase? database;
    var stage = OpenStage.engine;
    try {
      final probe = sqlite.sqlite3.openInMemory();
      stage = OpenStage.probe;
      try {
        if (probe.select('PRAGMA cipher_version').isEmpty || secret.length != 32) {
          throw StateError('Cipher unavailable');
        }
      } finally {
        probe.close();
      }
      stage = OpenStage.worker;
      database = JournalDatabase(_worker(file, secret));
      stage = OpenStage.schema;
      await database.customSelect('SELECT 1').getSingle();
      return database;
    } catch (error) {
      await database?.close();
      var cause = error;
      while (cause is DriftRemoteException) {
        cause = cause.remoteCause;
      }
      if (cause is JournalOpenFailure) throw cause;
      throw JournalOpenFailure(stage, cause);
    } finally {
      secret.fillRange(0, secret.length, 0);
    }
  }

  static Future<({JournalDatabase store, String zone})> open() async {
    final lease = await CoreHost().open(1);
    // A platform channel may return a read-only view into an engine-owned
    // buffer. Own the mutable copy sent to Drift and release the view promptly.
    final secret = Uint8List.fromList(lease.secret);
    try {
      try {
        lease.secret.fillRange(0, lease.secret.length, 0);
      } on UnsupportedError {
        // The engine controls the lifetime of immutable channel buffers.
      }
      lease.secret = Uint8List(0);
      if (lease.version != 1) throw StateError('Unsupported storage protocol');
      return (store: await encrypted(File(lease.path), secret), zone: lease.zone);
    } finally {
      secret.fillRange(0, secret.length, 0);
    }
  }

  @override
  int get schemaVersion => 2;
  @override
  Iterable<TableInfo> get allTables => const [];

  static const initialSchema = [
    'CREATE TABLE journal (id INTEGER PRIMARY KEY CHECK(id=1), revision INTEGER NOT NULL, payload TEXT NOT NULL)',
    'CREATE TABLE routine_version (id TEXT NOT NULL, version INTEGER NOT NULL CHECK(version>0), payload TEXT NOT NULL, PRIMARY KEY(id,version))',
    'CREATE TABLE active_routine (id TEXT PRIMARY KEY, version INTEGER NOT NULL, FOREIGN KEY(id,version) REFERENCES routine_version(id,version))',
    'CREATE TABLE local_day (id TEXT PRIMARY KEY, payload TEXT NOT NULL)',
    'CREATE TABLE checkin (id TEXT PRIMARY KEY, payload TEXT NOT NULL)',
    'CREATE TABLE product_event (id TEXT PRIMARY KEY, payload TEXT NOT NULL)',
  ];
  static const additions = [
    'CREATE TABLE schedule_outbox (id INTEGER PRIMARY KEY CHECK(id=1), revision INTEGER NOT NULL, FOREIGN KEY(id) REFERENCES journal(id))',
    'CREATE TABLE occurrence (id TEXT PRIMARY KEY, day TEXT NOT NULL REFERENCES local_day(id) ON DELETE CASCADE, routine TEXT NOT NULL, version INTEGER NOT NULL, slot INTEGER NOT NULL, UNIQUE(day,routine,version,slot))',
    'CREATE INDEX occurrence_day ON occurrence(day)',
    'CREATE TABLE step_result (parent TEXT NOT NULL REFERENCES occurrence(id) ON DELETE CASCADE, step TEXT NOT NULL, position INTEGER NOT NULL, outcome TEXT NOT NULL, PRIMARY KEY(parent,step), UNIQUE(parent,position))',
  ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) => transaction(() async {
      for (final sql in [...initialSchema, ...additions]) {
        await customStatement(sql);
      }
    }),
    onUpgrade: (_, from, to) => transaction(() async {
      if (from != 1 || to != 2) throw StateError('Unsupported schema');
      for (final sql in additions) {
        await customStatement(sql);
      }
      for (final day in (await _read('local_day')).entries) {
        await _index(day.key, day.value);
      }
      await customStatement('INSERT INTO schedule_outbox SELECT id, revision FROM journal');
    }),
    beforeOpen: (_) async {
      if ((await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
        throw StateError('Broken reference');
      }
    },
  );

  JournalFrame? _last;
  int revision = 0;

  Future<Rows> _read(String table) async {
    final records = <String, String>{};
    var cursor = '';
    while (true) {
      final page = await customSelect(
        'SELECT id, payload FROM $table WHERE id > ? ORDER BY id LIMIT 100',
        variables: [Variable.withString(cursor)],
      ).get();
      for (final row in page) {
        cursor = row.read<String>('id');
        records[cursor] = row.read<String>('payload');
      }
      if (page.length < 100) return records;
    }
  }

  @override
  Future<JournalFrame?> load() async {
    final state = await customSelect('SELECT revision, payload FROM journal WHERE id=1')
        .getSingleOrNull();
    if (state == null) return null;
    revision = state.read<int>('revision');
    return _last = JournalFrame(
      state.read<String>('payload'),
      await _read(
        '(SELECT id, payload FROM active_routine JOIN routine_version USING (id,version))',
      ),
      await _read('local_day'),
      await _read('checkin'),
      await _read('product_event'),
    );
  }

  Future<void> _index(String day, String value) async {
    final items = jsonDecode(value) as List;
    for (final (i, item) in items.indexed) {
      final plan = item['plan'];
      await customStatement('INSERT INTO occurrence VALUES (?,?,?,?,?)', [
        item['id'],
        day,
        plan['id'],
        plan['revision'],
        item['manual'] == true ? i + 1 : 0,
      ]);
      var position = 0;
      for (final step in plan['steps']) {
        await customStatement('INSERT INTO step_result VALUES (?,?,?,?)', [
          item['id'],
          step['id'],
          position++,
          step['outcome'],
        ]);
      }
    }
  }

  Future<void> _merge(String table, Rows before, Rows after) async {
    for (final id in before.keys.where((id) => !after.containsKey(id))) {
      await customStatement('DELETE FROM $table WHERE id=?', [id]);
    }
    for (final e in after.entries) {
      if (e.value == before[e.key]) continue;
      if (table == 'active_routine') {
        final v = jsonDecode(e.value)['revision'] as int;
        final previous = await customSelect(
          'SELECT payload FROM routine_version WHERE id=? AND version=?',
          variables: [Variable.withString(e.key), Variable.withInt(v)],
        ).getSingleOrNull();
        if (previous == null) {
          await customStatement('INSERT INTO routine_version VALUES (?,?,?)', [
            e.key,
            v,
            e.value,
          ]);
        } else if (previous.read<String>('payload') != e.value) {
          throw StateError('Version collision');
        }
        await customStatement('INSERT OR REPLACE INTO active_routine VALUES (?,?)', [e.key, v]);
      } else {
        if (table == 'local_day') {
          await customStatement('DELETE FROM occurrence WHERE day=?', [e.key]);
        }
        await customStatement('INSERT OR REPLACE INTO $table VALUES (?,?)', [e.key, e.value]);
        if (table == 'local_day') await _index(e.key, e.value);
      }
    }
  }

  @override
  Future<int> commit(JournalFrame frame) async {
    if (frame.sameAs(_last)) return revision;
    final next = revision + 1;
    await transaction(() async {
      final current = await customSelect('SELECT revision FROM journal').getSingleOrNull();
      if ((current?.read<int>('revision') ?? 0) != revision) {
        throw StateError('Stale writer');
      }
      await _merge('active_routine', _last?.plans ?? {}, frame.plans);
      await _merge('local_day', _last?.days ?? {}, frame.days);
      await _merge('checkin', _last?.checks ?? {}, frame.checks);
      await _merge('product_event', _last?.products ?? {}, frame.products);
      await customStatement(
        'INSERT INTO journal VALUES (1,?,?) ON CONFLICT(id) DO UPDATE SET revision=excluded.revision,payload=excluded.payload',
        [next, frame.header],
      );
      await customStatement('INSERT OR REPLACE INTO schedule_outbox VALUES (1,?)', [next]);
    });
    _last = frame;
    return revision = next;
  }

  @override
  Future<void> acknowledge(int revision) =>
      customStatement('DELETE FROM schedule_outbox WHERE revision=?', [revision]);
}
