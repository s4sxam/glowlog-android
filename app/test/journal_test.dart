import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/data/core_api.g.dart';
import 'package:glowlog/data/journal.dart';
import 'package:glowlog/main.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:sqlite3/sqlite3.dart' as sqlite;

Uint8List _key([int seed = 7]) => Uint8List.fromList(List.generate(32, (i) => i + seed));

void _start(Log g) => g.change(() {
  g.adult = g.onboarded = true;
  g.ageConfirmedAt = g.now;
  g.plans = [
    Plan(
      name: 'Morning',
      id: 'morning',
      minute: 465,
      steps: [
        CareStep(id: 'one', title: 'Wash'),
        CareStep(id: 'two', title: 'Moisturize'),
        CareStep(id: 'three', title: 'Protect', days: {1, 2, 3, 4, 5}),
      ],
    ),
  ];
  g.replan();
});

class _RecoveryStore implements JournalStore {
  bool reject = false;
  JournalFrame? last;
  int revision = 0;
  @override
  Future<int> commit(JournalFrame frame) async {
    if (reject) throw const FileSystemException('Synthetic full disk');
    last = frame;
    return ++revision;
  }

  @override
  Future<JournalFrame?> load() async => last;
  @override
  Future<void> acknowledge(int revision) async {}
  @override
  Future<void> close() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final monday = DateTime(2026, 12, 14);
  test('Update settings and deferral survive an upgrade without changing routines', () async {
    final store = _RecoveryStore();
    final old = Log(at: monday);
    _start(old);
    final frame = old.capture();
    final header = jsonDecode(frame.header) as Map<String, dynamic>..remove('autoUpdates');
    store.last = JournalFrame(
      jsonEncode(header),
      frame.plans,
      frame.days,
      frame.checks,
      frame.products,
    );
    old.dispose();
    final log = Log(at: monday);
    await log.attach(store);
    expect(log.autoUpdates, isTrue);
    log.save(() {
      log.autoUpdates = false;
      log.deferredUpdate = '1.0.3';
      log.updateDeferredAt = monday;
    });
    expect(await log.committed(), isTrue);
    log.dispose();
    final reopened = Log(at: monday);
    await reopened.attach(store);
    expect(reopened.autoUpdates, isFalse);
    expect(reopened.deferredUpdate, '1.0.3');
    expect(reopened.updateDeferredAt!.isAtSameMomentAs(monday), isTrue);
    expect(reopened.plans.single.name, 'Morning');
    reopened.reset();
    expect(reopened.autoUpdates, isTrue);
    expect(reopened.deferredUpdate, isNull);
    expect(reopened.updateDeferredAt, isNull);
    await reopened.committed();
    reopened.dispose();
  });

  test('Appearance survives a journal reopen, reset and a failed commit retry', () async {
    final store = _RecoveryStore();
    final log = Log(at: monday);
    await log.attach(store);
    _start(log);
    await log.committed();
    for (final mode in ThemeMode.values) {
      expect(log.save(() => log.appearanceTheme = mode), isTrue);
      expect(await log.committed(), isTrue);
      expect(jsonDecode(store.last!.header)['appearanceTheme'], mode.name);
      final reopened = Log(at: monday);
      await reopened.attach(store);
      expect(reopened.appearanceTheme, mode);
      expect(reopened.plans.single.name, 'Morning');
      reopened.dispose();
    }
    store.reject = true;
    log.save(() => log.appearanceTheme = ThemeMode.light);
    expect(await log.committed(), isFalse);
    expect(log.savingFailed, isTrue);
    expect(jsonDecode(store.last!.header)['appearanceTheme'], 'dark');
    store.reject = false;
    log.retrySave();
    expect(await log.committed(), isTrue);
    expect(jsonDecode(store.last!.header)['appearanceTheme'], 'light');
    log.reset();
    expect(log.appearanceTheme, ThemeMode.system);
    await log.committed();
    log.dispose();
  });

  test('Missing, unknown and malformed theme IDs fall back to system', () async {
    final source = Log(at: monday);
    _start(source);
    final frame = source.capture();
    for (final legacy in [null, 'unknown', 12]) {
      final header = jsonDecode(frame.header) as Map<String, dynamic>;
      header.remove('appearanceTheme');
      if (legacy != null) header['appearanceTheme'] = legacy;
      final store = _RecoveryStore()
        ..last = JournalFrame(
          jsonEncode(header),
          frame.plans,
          frame.days,
          frame.checks,
          frame.products,
        );
      final log = Log(at: monday)..appearanceTheme = ThemeMode.dark;
      await log.attach(store);
      expect(log.appearanceTheme, ThemeMode.system);
      expect(log.occurrences.single.steps, hasLength(3));
      log.dispose();
    }
    source.dispose();
  });
  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('glowlog-test-');
    file = File('${dir.path}/journal.db');
  });
  tearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test(
    'S1 | read-only engine reply opens, commits and reopens the encrypted journal',
    () async {
      const channel = 'dev.flutter.pigeon.glowlog.CoreHost.open';
      const codec = CoreHost.pigeonChannelCodec;
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var opens = 0;
      messenger.setMockMessageHandler(channel, (message) async {
        expect(codec.decodeMessage(message), [1]);
        opens++;
        final lease = CoreLease(version: 1, path: file.path, secret: _key(), zone: 'UTC');
        final reply = codec.encodeMessage([lease])!.asUnmodifiableView();
        final view = (codec.decodeMessage(reply) as List).single as CoreLease;
        expect(() => view.secret.fillRange(0, 32, 0), throwsUnsupportedError);
        expect(view.toString(), 'CoreLease(redacted)');
        return reply;
      });
      addTearDown(() => messenger.setMockMessageHandler(channel, null));
      final original = await JournalDatabase.open();
      try {
        expect(original.zone, 'UTC');
        final g = Log(at: monday);
        await g.attach(original.store, zone: original.zone);
        _start(g);
        expect(await g.committed(), isTrue);
      } finally {
        await original.store.close();
      }
      final next = await JournalDatabase.open();
      try {
        final g = Log(at: monday);
        await g.attach(next.store, zone: next.zone);
        expect(g.plans.single.name, 'Morning');
        expect(g.occurrences.single.steps, hasLength(3));
        expect(opens, 2);
      } finally {
        await next.store.close();
      }
    },
  );

  test('Startup diagnostics discard paths, SQL statements and error messages', () {
    final failure = JournalOpenFailure(
      OpenStage.schema,
      sqlite.SqliteException(
        extendedResultCode: 13,
        message: 'sensitive content',
        causingStatement: 'private statement',
      ),
    );
    expect(failure.code, 'START_SCHEMA_DB13');
    expect(failure.toString(), isNot(contains('sensitive')));
    expect(failure.toString(), isNot(contains('private')));
  });

  test('AC-R2/R3/R4 | encrypted restart, old snapshots, reorder and gap days', () async {
    final secret = _key();
    var db = await JournalDatabase.encrypted(file, secret);
    expect(secret, everyElement(0));
    final first = Log(at: monday);
    await first.attach(db, zone: 'Asia/Kolkata');
    _start(first);
    expect(await first.committed(), isTrue);
    final current = first.occurrences.single;
    first.change(() {
      current.started = true;
      current.steps.first.outcome = Outcome.done;
      first.record(monday, Checkin(rating: 4, note: 'SYNTHETIC_NOTE_931'));
      first.products.add(
        ProductEvent(
          id: 'p1',
          date: monday,
          kind: ProductKind.started,
          name: 'Product A',
          reminderDay: dayOffset(monday, 1),
          reminderMinute: 540,
        ),
      );
      first.prompted.add(monday);
      first.haptics = false;
      first.quietHours = true;
    });
    first.change(() {
      final edit = first.plans.single.copy();
      edit.revision++;
      edit.steps.first.title = 'Gentle wash';
      edit.steps = edit.steps.reversed.toList();
      first.plans = [edit];
      first.replan();
    });
    expect(await first.committed(), isTrue);
    expect(await db.customSelect('SELECT id FROM routine_version').get(), hasLength(2));
    await db.acknowledge(db.revision - 1);
    expect(await db.customSelect('SELECT revision FROM schedule_outbox').get(), hasLength(1));
    await db.acknowledge(db.revision);
    expect(await db.customSelect('SELECT revision FROM schedule_outbox').get(), isEmpty);
    await db.close();
    final bytes = file.readAsBytesSync();
    expect(bytes.length, greaterThan(100));
    expect(latin1.decode(bytes), isNot(contains('SQLite format 3')));
    expect(latin1.decode(bytes), isNot(contains('SYNTHETIC_NOTE_931')));

    db = await JournalDatabase.encrypted(file, _key());
    final after = Log(at: dayOffset(monday, 3));
    await after.attach(db, zone: 'Europe/Paris');
    final old = after.history[monday]!.single;
    expect(old.id, current.id);
    expect(old.steps.first.title, 'Wash');
    expect(old.steps.first.outcome, Outcome.done);
    expect(old.zone, 'Asia/Kolkata');
    expect(old.steps.last.outcome, Outcome.missed);
    expect(
      after.history[dayOffset(monday, 1)]!.single.steps.every(
        (s) => s.outcome == Outcome.missed,
      ),
      isTrue,
    );
    expect(after.occurrences.single.steps.map((s) => s.title), [
      'Protect',
      'Moisturize',
      'Gentle wash',
    ]);
    expect(after.checks[monday]!.rating, 4);
    expect(after.checks[monday]!.count, isNull);
    expect(after.products.single.reminderMinute, 540);
    expect(after.prompted, contains(monday));
    expect(after.haptics, isFalse);
    expect(after.quietHours, isTrue);
    expect(after.history.length, 4);
    expect(after.history.values.expand((rows) => rows).map((o) => o.id).toSet().length, 4);
    await db.close();
  });

  test('S1 | encrypted v1 fixture migrates without altering the original log', () async {
    final draft = Log(at: monday);
    _start(draft);
    final source = draft.capture();
    final original = sqlite.sqlite3.open(file.path);
    configureCipher(original, _key());
    for (final stmt in JournalDatabase.initialSchema) {
      original.execute(stmt);
    }
    original.execute('INSERT INTO journal VALUES(1,8,?)', [source.header]);
    original.execute('INSERT INTO routine_version VALUES(?,1,?)', [
      'morning',
      source.plans['morning'],
    ]);
    original.execute('INSERT INTO active_routine VALUES(?,1)', ['morning']);
    original.execute('INSERT INTO local_day VALUES(?,?)', [
      source.days.keys.single,
      source.days.values.single,
    ]);
    original.execute('PRAGMA user_version=1');
    original.close();
    final db = await JournalDatabase.encrypted(file, _key());
    expect((await db.load())!.sameAs(source), isTrue);
    expect(db.revision, 8);
    expect(await db.customSelect('SELECT * FROM step_result').get(), hasLength(3));
    expect((await db.customSelect('PRAGMA user_version').getSingle()).data.values.single, 2);
    await db.close();
  });

  test('S1 | wrong key cannot replace a previously encrypted file', () async {
    final db = await JournalDatabase.encrypted(file, _key());
    final g = Log(at: monday);
    _start(g);
    await db.commit(g.capture());
    await db.close();
    await expectLater(JournalDatabase.encrypted(file, _key(44)), throwsStateError);
    final reopened = await JournalDatabase.encrypted(file, _key());
    expect((await reopened.load())!.sameAs(g.capture()), isTrue);
    await reopened.close();
  });

  test('AC-R2 | duplicate step identity rolls the whole transaction back', () async {
    final db = await JournalDatabase.encrypted(file, _key());
    final g = Log(at: monday);
    _start(g);
    final before = g.capture();
    await db.commit(before);
    g.occurrences.single.steps.last.id = 'one';
    g.record(monday, Checkin(rating: 3));
    await expectLater(db.commit(g.capture()), throwsA(anything));
    expect((await db.load())!.sameAs(before), isTrue);
    expect(db.revision, 1);
    await db.close();
  });

  test('A failed write retains the last good frame and retries exactly once', () async {
    final store = _RecoveryStore();
    final g = Log(at: monday);
    await g.attach(store);
    _start(g);
    expect(await g.committed(), isTrue);
    store.reject = true;
    g.save(() => g.record(monday, Checkin(rating: 5)));
    expect(await g.committed(), isFalse);
    expect(g.savingFailed, isTrue);
    expect(store.last!.checks, isEmpty);
    expect(g.save(() => g.record(monday, null)), isFalse);
    store.reject = false;
    g.retrySave();
    expect(await g.committed(), isTrue);
    expect(store.last!.checks, hasLength(1));
    expect(store.revision, 2);
  });

  test('AC-M1/R4 | skipped, excused, neutral and duplicate civil days', () {
    final g = Log(at: monday);
    _start(g);
    final o = g.occurrences.single;
    for (final s in o.steps) {
      s.outcome = Outcome.excused;
    }
    expect(g.dayResult(monday), isNull);
    o.steps.first.outcome = Outcome.done;
    expect(g.dayResult(monday), 1);
    o.steps.last.outcome = Outcome.skipped;
    expect(g.dayResult(monday), 0);
    g.tick();
    g.tick();
    expect(g.occurrences.single.id, o.id);
    expect(g.history, hasLength(1));
  });
}
