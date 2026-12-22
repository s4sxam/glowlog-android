part of 'main.dart';

/// Civil-day projections intentionally carry no product text, step titles,
/// notes, ratings, Vault IDs, photos, names, or arbitrary navigation paths.
int _reminderDay(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

DateTime _localDay(int epochDay) {
  final utc = DateTime.fromMillisecondsSinceEpoch(
    epochDay * Duration.millisecondsPerDay,
    isUtc: true,
  );
  return DateTime(utc.year, utc.month, utc.day);
}

// A timer can belong to an extra run of a routine. Match its own occurrence
// and step position, even when the countdown finished before the app opened.
// The native receiver stores only the opaque digest of this route.
String _timerRoute(Occurrence o) => 'cue/${o.id}/${o.currentIndex}';

Occurrence? reminderTarget(
  Log g,
  DateTime date,
  String? route,
  int generation,
  ReminderAction action,
) {
  if (route == null) return null;
  final rows = g.history[date] ?? const <Occurrence>[];
  for (final o in rows) {
    if (o.plan.revision != generation) continue;
    if (!o.manual && route == o.plan.id) return o;
    if (action == ReminderAction.start &&
        date == g.today &&
        !o.closed &&
        route == _timerRoute(o) &&
        o.steps[o.currentIndex!].id == o.timer.stepId &&
        (o.timer.phase == TimerPhase.running || o.timer.phase == TimerPhase.finished)) {
      return o;
    }
  }
  return null;
}

ReminderPlan reminderPlan(Log g) {
  final jobs = <ReminderJob>[];
  final first = g.today;
  final enabled = g.adult && g.onboarded;
  final reminders = enabled && g.permission != 'off';
  void project(
    String key,
    ReminderKind kind,
    DateTime day,
    int minute, {
    int generation = 1,
    int snooze = 0,
    int elapsed = 0,
    int boot = -1,
  }) {
    jobs.add(
      ReminderJob(
        key: key,
        kind: kind,
        day: _reminderDay(day),
        minute: minute,
        generation: generation,
        snooze: snooze,
        elapsedDeadline: elapsed,
        boot: boot,
      ),
    );
  }

  if (reminders) {
    for (var i = 0; i < 7; i++) {
      final day = dayOffset(first, i);
      final paused =
          g.pauseStart != null &&
          !day.isBefore(g.pauseStart!) &&
          (g.pauseEnd == null || day.isBefore(g.pauseEnd!));
      for (final p in g.plans) {
        if (!p.remind || !p.days.contains(day.weekday)) continue;
        final occurrence = g.history[day]
            ?.where((o) => o.plan.id == p.id && !o.manual)
            .firstOrNull;
        if (occurrence != null) {
          if (occurrence.started || occurrence.closed || occurrence.plan.revision != p.revision)
            continue;
        } else if (i == 0 ||
            !p.steps.any(
              (s) => s.days?.contains(day.weekday) != false && !(s.strong && paused),
            )) {
          continue;
        }
        project(
          p.id,
          ReminderKind.routine,
          day,
          p.minute,
          generation: p.revision,
          snooze: p.snooze,
        );
      }
      if (day.weekday == g.photoDay && (g.weekly || g.photoReminder)) {
        final kind = g.weekly && g.photoReminder
            ? ReminderKind.combined
            : g.weekly
            ? ReminderKind.weekly
            : ReminderKind.photoDay;
        project('weekly', kind, day, g.photoMinute);
      }
      for (final p in g.products) {
        if (p.reminderDay == day && p.reminderMinute != null) {
          project(p.id, ReminderKind.patch, day, p.reminderMinute!);
        }
      }
    }
  }
  if (enabled) {
    for (final o in g.occurrences) {
      final t = o.timer;
      if (!o.closed &&
          t.phase == TimerPhase.running &&
          t.boot >= 0 &&
          t.stepId == o.steps[o.currentIndex!].id) {
        project(
          _timerRoute(o),
          ReminderKind.timer,
          first,
          0,
          generation: o.plan.revision,
          elapsed: t.deadline,
          boot: t.boot,
        );
      }
    }
  }
  return ReminderPlan(
    today: _reminderDay(first),
    budget: g.budget,
    follow: g.followUp,
    quiet: g.quietHours,
    quietStart: g.quietStart,
    quietEnd: g.quietEnd,
    jobs: jobs,
  );
}

class Reminders implements ReminderEvents {
  Reminders._(this.g, this._navigate);
  final Log g;
  final ValueChanged<String> _navigate;
  final _host = ReminderHost();
  static Reminders? _live;
  static const _version = 1;
  ReminderStatus? _status;
  bool _draining = false;
  bool _again = false;

  static bool attachedTo(Log g) => identical(g, _live?.g);
  static ReminderStatus? status(Log g) => attachedTo(g) ? _live?._status : null;

  static Future<void> start(Log g, ValueChanged<String> navigate) async {
    _live = Reminders._(g, navigate);
    ReminderEvents.setUp(_live);
    await resume(g);
  }

  static Future<void> resume(Log g) async {
    if (!attachedTo(g)) return;
    final live = _live!;
    final snapshot = await live._read();
    if (snapshot == null) {
      // A restored elapsed timestamp is meaningless without a native boot
      // sample. The user can still restart the timer manually.
      for (final occurrence in g.occurrences) {
        occurrence.timer.interruptUnverified();
      }
      g.refresh();
      return;
    }
    // A live DB writer, if present, resolves its own fence. After a cold
    // restart replay the durable App state even if the old fence survives.
    if (!await g.committed() || !attachedTo(g)) return;
    await live._drain();
    // A Start action may itself have begun a write. Never publish an
    // uncommitted projection or clear a later revision's outbox.
    if (!await g.committed() || !attachedTo(g) || g._pending != null) return;
    final db = g._store;
    final revision = db is JournalDatabase ? db.revision : null;
    if (await sync(g) && revision != null && db != null && !g._disposed) {
      try {
        await db.acknowledge(revision);
      } catch (_) {
        // Replay on resume. The already applied plan is idempotent.
      }
    }
  }

  static Future<bool> prepare(Log g) async =>
      !attachedTo(g) || (await _live!._call(ReminderOperation.prepare))?.pending == true;

  static Future<void> abort(Log g) async {
    if (attachedTo(g)) await _live!._call(ReminderOperation.abort);
  }

  static Future<bool> sync(Log g) async {
    if (!attachedTo(g)) return true;
    final result = await _live!._call(ReminderOperation.project, plan: reminderPlan(g));
    if (result == null || result.pending) {
      if (attachedTo(g)) _live?._status = result;
      if (!g._disposed) g._publish();
      return false;
    }
    _live?._status = result;
    if (!g._disposed) g._publish();
    return true;
  }

  static Future<bool> clear() async {
    final live = _live;
    if (live == null) return true;
    if (await live._call(ReminderOperation.clear) == null) return false;
    live._status = null;
    return true;
  }

  static Future<ReminderStatus?> perform(Log g, ReminderOperation operation) async {
    if (!attachedTo(g)) return null;
    return _live!._read(operation);
  }

  Future<ReminderStatus?> _call(
    ReminderOperation operation, {
    ReminderPlan? plan,
    String? receipt,
    List<String> routes = const [],
  }) async {
    try {
      final result = await _host.execute(
        ReminderCommand(
          version: _version,
          operation: operation,
          plan: plan,
          receipt: receipt,
          routes: routes,
        ),
      );
      return result.version == _version && attachedTo(g) ? result : null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<ReminderStatus?> _read([
    ReminderOperation operation = ReminderOperation.status,
  ]) async {
    final result = await _call(operation);
    if (result == null) {
      _status = null;
      return null;
    }
    _status = result;
    TimerStateData.sample(result.elapsed, result.boot);
    for (final o in g.occurrences) {
      o.timer.reconcile();
    }
    if (g.permission != 'off' || operation == ReminderOperation.request) {
      g.permission = !result.notifications || !result.channel
          ? 'denied'
          : result.exact
          ? 'exact'
          : 'approximate';
    }
    g.testFailed = result.test == ReminderTest.failed;
    g.refresh();
    return result;
  }

  @override
  void changed() {
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    if (await _read() != null && await g.committed()) await _drain();
  }

  /// Skip is a durable native action, imported only into the matching unstarted
  /// snapshot. Android callbacks never record completion. Duplicate receipts
  /// find a closed or already started occurrence and are harmless.
  Future<void> _drain() async {
    if (_draining) {
      _again = true;
      return;
    }
    _draining = true;
    try {
      for (var n = 0; n < 32 && attachedTo(g); n++) {
        final routes = <String>{
          for (final p in g.plans) p.id,
          for (final o in g.occurrences)
            if (!o.closed) _timerRoute(o),
          for (final day in g.history.values)
            for (final o in day) o.plan.id,
        }.toList();
        final event = (await _call(ReminderOperation.status, routes: routes))?.entry;
        if (event == null) return;
        final ready = g.adult && g.onboarded;
        final date = _localDay(event.day);
        final plan = event.route >= 0 && event.route < routes.length
            ? routes[event.route]
            : null;
        final occurrence = reminderTarget(g, date, plan, event.generation, event.action);
        if (ready &&
            event.action == ReminderAction.skip &&
            occurrence != null &&
            !occurrence.started &&
            !date.isAfter(g.today)) {
          final rows = occurrence.steps
              .where((s) => s.open || s.outcome == Outcome.missed)
              .toList();
          if (rows.isNotEmpty) {
            final saved = g.save(() {
              occurrence.started = true;
              occurrence.timer = TimerStateData();
              for (final step in rows) {
                step.outcome = Outcome.skipped;
                step.reason = 'notification';
              }
            });
            if (!saved || !await g.committed()) return;
          }
        }
        if (ready && event.action != ReminderAction.skip && attachedTo(g)) {
          final route = switch (event.action) {
            ReminderAction.start
                when occurrence != null && !occurrence.closed && date == g.today =>
              '/session/${occurrence.id}?generation=${event.generation}',
            ReminderAction.reports => '/reports',
            ReminderAction.vault => '/vault',
            ReminderAction.health => '/more/reminder-status',
            _ => '/today',
          };
          _navigate(route);
        }
        if (await _call(ReminderOperation.acknowledge, receipt: event.receipt) == null) return;
      }
    } finally {
      _draining = false;
      if (_again) {
        _again = false;
        unawaited(_drain());
      }
    }
  }
}
