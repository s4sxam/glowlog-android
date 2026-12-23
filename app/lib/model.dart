part of 'main.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime dayOffset(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);
DateTime weekOf(DateTime d, int firstWeekday) =>
    dayOffset(d, -((d.weekday - firstWeekday) % 7));

enum Outcome { pending, active, done, skipped, excused, missed }

class CareStep {
  CareStep({
    required this.id,
    required this.title,
    this.product = '',
    this.notes = '',
    this.type = 'Other',
    this.tag = '',
    this.reason = '',
    this.seconds = 0,
    this.days,
    this.icon = GlowGlyph.drop,
    this.tone = Tone.sage,
    this.outcome = Outcome.pending,
  });
  String id, title, product, notes, type, tag, reason;
  int seconds;
  DateTime? finishedUtc;
  Set<int>? days;
  GlowGlyph icon;
  Tone tone;
  Outcome outcome;
  CareStep copy() => CareStep(
    id: id,
    title: title,
    product: product,
    notes: notes,
    type: type,
    tag: tag,
    reason: reason,
    seconds: seconds,
    days: days?.toSet(),
    icon: icon,
    tone: tone,
    outcome: outcome,
  );
  bool get strong => tag.isNotEmpty;
  bool get open => outcome == Outcome.pending || outcome == Outcome.active;
}

class Plan {
  Plan({
    required this.id,
    required this.name,
    required this.minute,
    required this.steps,
    this.revision = 1,
    this.snooze = 10,
    this.remind = true,
    this.custom = false,
    Set<int>? days,
  }) : days = days ?? {1, 2, 3, 4, 5, 6, 7};
  String id, name;
  int minute, revision, snooze;
  bool remind, custom;
  Set<int> days;
  List<CareStep> steps;
  Plan copy() => Plan(
    id: id,
    name: name,
    minute: minute,
    steps: steps.map((s) => s.copy()).toList(),
    revision: revision,
    snooze: snooze,
    remind: remind,
    custom: custom,
    days: days.toSet(),
  );
}

class Occurrence {
  Occurrence({
    required this.id,
    required this.date,
    required this.plan,
    this.started = false,
    this.manual = false,
  });
  String id;
  DateTime date;
  Plan plan;
  bool started, manual;
  String zone = 'local';
  int offsetMinutes = 0;
  TimerStateData timer = TimerStateData();
  List<CareStep> get steps => plan.steps;
  int get eligible => steps.where((s) => s.outcome != Outcome.excused).length;
  int get done => steps.where((s) => s.outcome == Outcome.done).length;
  int get remaining => steps.where((s) => s.open).length;
  bool get complete => eligible > 0 && done == eligible;
  bool get closed => remaining == 0;
  int? get currentIndex {
    final i = steps.indexWhere((s) => s.open);
    return i < 0 ? null : i;
  }
}

class Checkin {
  Checkin({this.rating, this.count, this.irritated = false, this.note = ''});
  int? rating, count;
  bool irritated;
  String note;
  Checkin copy() => Checkin(rating: rating, count: count, irritated: irritated, note: note);
}

// A live projection of the encrypted journal. Attach the store before routing
// to user pages. Test fixtures deliberately have no platform connections.
class Log extends ChangeNotifier {
  Log({DateTime? at, this.secureWindow = false})
    : _fixed = at,
      clock = ValueNotifier(at ?? DateTime.now());
  final ValueNotifier<DateTime> clock;
  int clockEpoch = 0;
  bool autoUpdates = true;
  String? deferredUpdate;
  DateTime? updateDeferredAt;
  ({String name, int code})? installedVersion;
  ThemeMode _appearanceTheme = ThemeMode.system;
  bool _themeChosen = false, _themeOffered = false;
  ThemeMode get appearanceTheme => _appearanceTheme;
  set appearanceTheme(ThemeMode value) {
    _appearanceTheme = value;
    _themeChosen = true;
  }

  bool get needsFirstTheme =>
      !_disposed &&
      _store != null &&
      !opening &&
      launchError == null &&
      !savingFailed &&
      !_themeChosen &&
      !_themeOffered;
  DateTime? _fixed;
  JournalStore? _store;
  JournalFrame? _saved;
  Future<bool>? _pending;
  bool _dirty = false, _disposed = false;
  bool savingFailed = false, opening = false, quietHours = false;
  String currentZone = 'local';
  Future<void> Function()? reopen;
  Map<String, int> _versions = {};
  Map<DateTime, DateTime> freezeAnchors = {};
  int nextRevision(String planId) => (_versions[planId] ?? 0) + 1;

  @override
  void dispose() {
    _disposed = true;
    clock.dispose();
    final db = _store;
    if (db != null) unawaited(committed().then((_) => db.close()));
    super.dispose();
  }

  DateTime get now => _fixed ?? DateTime.now();
  DateTime get today => dateOnly(now);
  int get minute => now.hour * 60 + now.minute;
  List<Plan> plans = [];
  Map<DateTime, List<Occurrence>> history = {};
  Map<DateTime, Checkin> checks = {};
  Map<DateTime, int> revisions = {};
  Set<DateTime> prompted = {}, freezes = {}, photoDays = {}, declined = {};
  List<ProductEvent> products = [];
  String skin = '', stage = '/onboarding/welcome';
  Set<String> concerns = {};
  DateTime? ageConfirmedAt;
  bool adult = false,
      onboarded = false,
      pregnant = false,
      haptics = true,
      autoStart = false,
      secureWindow,
      failNext = false;
  bool systemReduced = false;
  int motionMode = 0;
  bool get reduce => motionMode == 1;
  set reduce(bool v) => motionMode = v ? 1 : 0;
  int weekStart = 1,
      photoDay = 7,
      photoMinute = 540,
      budget = 3,
      quietStart = 1320,
      quietEnd = 420;
  bool followUp = true, weekly = true, photoReminder = true, testFailed = false;
  String permission = 'off';
  DateTime? pauseStart, pauseEnd, pauseDismissed;
  bool get paused =>
      pauseStart != null &&
      !today.isBefore(pauseStart!) &&
      (pauseEnd == null || today.isBefore(pauseEnd!));
  bool get suggest =>
      !paused &&
      pauseDismissed != today &&
      checks[today]?.irritated == true &&
      checks[dayOffset(today, -1)]?.irritated == true;
  List<Occurrence> get occurrences => history[today] ?? const [];
  Occurrence? find(String id) => occurrences.where((o) => o.id == id).firstOrNull;
  int _generation = 0;
  bool _writing = false;
  void _publish() => notifyListeners();
  void refresh() {
    if (_disposed) return;
    _enqueue();
    _publish();
  }

  void change(VoidCallback action) {
    action();
    refresh();
  }

  bool save(VoidCallback action) {
    if (_writing || savingFailed || opening || _disposed) return false;
    if (failNext) {
      failNext = false;
      return false;
    }
    _writing = true;
    try {
      change(action);
      return true;
    } finally {
      _writing = false;
    }
  }

  void pause(int? days) {
    pauseStart = today;
    pauseEnd = days == null ? null : dayOffset(today, days);
    _applyPause();
  }

  void endPause() {
    pauseEnd = today;
    pauseDismissed = today;
    _applyPause();
  }

  void _applyPause() {
    for (final o in occurrences) {
      for (final step in o.steps) {
        if (paused && step.strong && step.open) {
          step.outcome = Outcome.excused;
          step.reason = 'pause';
          if (o.timer.stepId == step.id) o.timer = TimerStateData();
        } else if (!paused && step.reason == 'pause') {
          step.outcome = Outcome.pending;
          step.reason = '';
        }
      }
    }
  }

  Occurrence snapshot(Plan p, DateTime date, {bool manual = false}) {
    final plan = p.copy();
    if (!manual) plan.steps.removeWhere((s) => s.days?.contains(date.weekday) == false);
    final scheduled = DateTime(date.year, date.month, date.day, p.minute ~/ 60, p.minute % 60);
    return Occurrence(id: 'o${++_generation}', date: date, plan: plan, manual: manual)
      ..zone = currentZone
      ..offsetMinutes = scheduled.timeZoneOffset.inMinutes;
  }

  void replan() {
    for (final p in plans) {
      _versions[p.id] = math.max(_versions[p.id] ?? 0, p.revision);
    }
    final current = occurrences;
    final preserved = current
        .where(
          (o) => o.started || o.manual || o.steps.any((s) => !s.open && s.reason != 'pause'),
        )
        .toList();
    for (final p in plans) {
      if (!p.days.contains(today.weekday) || preserved.any((o) => o.plan.id == p.id)) continue;
      final match = current
          .where((o) => o.plan.id == p.id && o.plan.revision == p.revision)
          .firstOrNull;
      final o = match ?? snapshot(p, today);
      if (o.steps.isNotEmpty) preserved.add(o);
    }
    history[today] = preserved
      ..sort((a, b) {
        final byTime = a.plan.minute.compareTo(b.plan.minute);
        return byTime == 0
            ? plans
                  .indexWhere((p) => p.id == a.plan.id)
                  .compareTo(plans.indexWhere((p) => p.id == b.plan.id))
            : byTime;
      });
    _applyPause();
  }

  // Ordinary ticks belong only to the clock lane. A day change still runs
  // the journal's existing reconciliation (including any missed days).
  void tick({bool minuteOnly = false, bool snap = false}) {
    final previous = clock.value;
    final current = now;
    final sameDay = dateOnly(previous) == dateOnly(current);
    final delta = (current.hour - previous.hour) * 60 + current.minute - previous.minute;
    final offsetChanged = previous.timeZoneOffset != current.timeZoneOffset;
    if (snap || !sameDay || offsetChanged || delta != 1) clockEpoch++;
    clock.value = current;
    if (minuteOnly && sameDay && !offsetChanged) return;
    if (!onboarded) {
      if (_store != null && !adult && _saved == null) {
        _publish();
      } else {
        refresh();
      }
      return;
    }
    final target = today;
    final earlier = history.keys.where((day) => day.isBefore(target)).toList()..sort();
    if (earlier.isNotEmpty) {
      // Reconstruct every intervening civil day. Never infer a completion from
      // elapsed time, and never rewrite a closed day after a clock rollback.
      for (var day = earlier.last; day.isBefore(target); day = dayOffset(day, 1)) {
        final pausedThen =
            pauseStart != null &&
            !day.isBefore(pauseStart!) &&
            (pauseEnd == null || day.isBefore(pauseEnd!));
        final rows = history.putIfAbsent(
          day,
          () => [
            for (final plan in plans)
              if (plan.days.contains(day.weekday) &&
                  plan.steps.any((s) => s.days?.contains(day.weekday) != false))
                snapshot(plan, day),
          ],
        );
        for (final o in rows) {
          for (final step in o.steps.where((s) => s.open)) {
            if (pausedThen && step.strong) {
              step.outcome = Outcome.excused;
              step.reason = 'pause';
            } else {
              step.outcome = Outcome.missed;
            }
          }
          if (o.timer.phase == TimerPhase.running) o.timer = TimerStateData();
        }
      }
    }
    if (!history.containsKey(target)) replan();
    refresh();
  }

  int? dayResult(DateTime d) {
    final steps = (history[d] ?? [])
        .where((o) => !o.manual)
        .expand((o) => o.steps)
        .where((s) => s.outcome != Outcome.excused);
    return steps.isEmpty
        ? null
        : steps.every((s) => s.outcome == Outcome.done)
        ? 1
        : 0;
  }

  int streakAt(DateTime end) => streakSummary(end).current;

  int get streak => streakAt(today);
  DateTime get yesterday => dayOffset(today, -1);
  bool get canFreeze => canOfferFreeze;
  void record(DateTime d, Checkin? value) {
    final previous = checks[d];
    if (previous?.rating == value?.rating &&
        previous?.count == value?.count &&
        previous?.irritated == value?.irritated &&
        previous?.note == value?.note)
      return;
    if (value == null) {
      checks.remove(d);
    } else {
      checks[d] = value;
    }
    if (d.isBefore(today)) revisions[d] = (revisions[d] ?? 0) + 1;
  }

  void reset() {
    autoUpdates = true;
    deferredUpdate = null;
    updateDeferredAt = null;
    plans = [];
    history = {};
    checks = {};
    revisions = {};
    prompted = {};
    freezes = {};
    freezeAnchors = {};
    _versions = {};
    quietHours = false;
    declined = {};
    photoDays = {};
    products = [];
    adult = onboarded = pregnant = autoStart = failNext = testFailed = false;
    pauseStart = pauseEnd = pauseDismissed = ageConfirmedAt = null;
    stage = '/onboarding/welcome';
    skin = '';
    concerns = {};
    permission = 'off';
    weekStart = 1;
    photoDay = 7;
    photoMinute = 540;
    budget = 3;
    quietStart = 1320;
    quietEnd = 420;
    motionMode = 0;
    _appearanceTheme = ThemeMode.system;
    _themeChosen = _themeOffered = false;
    haptics = followUp = weekly = photoReminder = true;
    _fixed = null;
    clockEpoch++;
    clock.value = now;
    resetHabits(this);
    vaultReset();
    refresh();
  }
}
