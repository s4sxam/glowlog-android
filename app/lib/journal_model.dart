part of 'main.dart';

typedef _Json = Map<String, dynamic>;
String _dateKey(DateTime value) => value.toIso8601String().split('T').first;
DateTime? _date(String? text) => text == null ? null : DateTime.parse(text);
List<String> _dates(Iterable<DateTime> dates) => dates.map(_dateKey).toList()..sort();
Set<int> _days(List values) => Set<int>.from(values);
Set<DateTime> _dateSet(List values) => values.cast<String>().map(DateTime.parse).toSet();

_Json _encodeStep(CareStep s) => {
  'id': s.id,
  'title': s.title,
  'product': s.product,
  'notes': s.notes,
  'type': s.type,
  'tag': s.tag,
  'reason': s.reason,
  'seconds': s.seconds,
  'days': s.days?.toList()?..sort(),
  'icon': s.icon.name,
  'tone': s.tone.name,
  'outcome': s.outcome.name,
  'finished': s.finishedUtc?.toIso8601String(),
};
CareStep _decodeStep(_Json data) => CareStep(
  id: data['id'],
  title: data['title'],
  product: data['product'],
  notes: data['notes'],
  type: data['type'],
  tag: data['tag'],
  reason: data['reason'],
  seconds: data['seconds'],
  days: data['days'] == null ? null : _days(data['days']),
  icon: GlowGlyph.values.byName(data['icon']),
  tone: Tone.values.byName(data['tone']),
  outcome: Outcome.values.byName(data['outcome']),
)..finishedUtc = _date(data['finished']);

_Json _encodePlan(Plan p) => {
  'id': p.id,
  'name': p.name,
  'revision': p.revision,
  'minute': p.minute,
  'steps': p.steps.map(_encodeStep).toList(),
  'days': p.days.toList()..sort(),
  'remind': p.remind,
  'custom': p.custom,
  'snooze': p.snooze,
};
Plan _decodePlan(_Json data) => Plan(
  id: data['id'],
  name: data['name'],
  revision: data['revision'],
  minute: data['minute'],
  steps: [for (final s in data['steps']) _decodeStep(s)],
  days: _days(data['days']),
  remind: data['remind'],
  custom: data['custom'],
  snooze: data['snooze'],
);

_Json _occurrence(Occurrence o) => {
  'id': o.id,
  'plan': _encodePlan(o.plan),
  'started': o.started,
  'manual': o.manual,
  'timer': o.timer.toMap(),
  'offset': o.offsetMinutes,
  'zone': o.zone,
};
Occurrence _restoreOccurrence(_Json data, DateTime date) =>
    Occurrence(
        id: data['id'],
        date: date,
        plan: _decodePlan(data['plan']),
        started: data['started'],
        manual: data['manual'],
      )
      ..timer = TimerStateData.fromMap(data['timer'])
      ..offsetMinutes = data['offset'] ?? 0
      ..zone = data['zone'] ?? 'local';

String _encodeCheck(Checkin value) => jsonEncode({
  'rating': value.rating,
  'count': value.count,
  'irritated': value.irritated,
  'note': value.note,
});
Checkin _restoreCheck(_Json data) => Checkin(
  rating: data['rating'],
  count: data['count'],
  irritated: data['irritated'],
  note: data['note'],
);
String _encodeProduct(ProductEvent p) => jsonEncode({
  'id': p.id,
  'day': _dateKey(p.date),
  'kind': p.kind.name,
  'name': p.name,
  'replacement': p.replacement,
  'note': p.note,
  'reminder': p.reminderDay == null ? null : _dateKey(p.reminderDay!),
  'minute': p.reminderMinute,
});
ProductEvent _restoreProduct(_Json data) => ProductEvent(
  id: data['id'],
  date: DateTime.parse(data['day']),
  kind: ProductKind.values.byName(data['kind']),
  name: data['name'],
  replacement: data['replacement'],
  note: data['note'],
  reminderDay: _date(data['reminder']),
  reminderMinute: data['minute'],
);

/// No birth year, underage decision, Vault photo metadata or credentials
/// belong in a journal frame. A day is keyed by its original civil date.
extension JournalBinding on Log {
  JournalFrame capture() {
    final d = _habits(this);
    final header = {
      'format': 1,
      'generation': _generation,
      'serial': d.serial,
      'adult': adult,
      'confirmed': ageConfirmedAt?.toUtc().toIso8601String(),
      'onboarded': onboarded,
      'stage': stage,
      'skin': skin,
      'concerns': concerns.toList(),
      'pregnant': pregnant,
      'haptics': haptics,
      'autoStart': autoStart,
      'motion': motionMode,
      'autoUpdates': autoUpdates,
      if (deferredUpdate != null) 'deferredUpdate': deferredUpdate,
      if (updateDeferredAt != null)
        'updateDeferredAt': updateDeferredAt!.toUtc().toIso8601String(),
      'appearanceTheme': appearanceTheme.name,
      'themeChosen': _themeChosen,
      'weekStart': weekStart,
      'photoDay': photoDay,
      'photoMinute': photoMinute,
      'budget': budget,
      'quietStart': quietStart,
      'quietEnd': quietEnd,
      'quiet': quietHours,
      'followUp': followUp,
      'weekly': weekly,
      'photoReminder': photoReminder,
      'permission': permission,
      'pauseStart': pauseStart?.toIso8601String(),
      'pauseEnd': pauseEnd?.toIso8601String(),
      'pauseDismissed': pauseDismissed?.toIso8601String(),
      'revisions': {for (final e in revisions.entries) _dateKey(e.key): e.value},
      'anchors': {for (final e in freezeAnchors.entries) _dateKey(e.key): _dateKey(e.value)},
      'prompted': _dates(prompted),
      'freezes': _dates(freezes),
      'declined': _dates(declined),
      'active': [for (final p in plans) p.id],
      'productOrder': [for (final p in products) p.id],
      'latest': _versions,
      if (!onboarded && adult)
        'draft': {'template': d.template, 'plans': d.plans.map(_encodePlan).toList()},
    };
    return JournalFrame(
      jsonEncode(header),
      {for (final p in plans) p.id: jsonEncode(_encodePlan(p))},
      {
        for (final day in history.entries)
          _dateKey(day.key): jsonEncode(day.value.map(_occurrence).toList()),
      },
      {for (final e in checks.entries) _dateKey(e.key): _encodeCheck(e.value)},
      {for (final p in products) p.id: _encodeProduct(p)},
    );
  }

  void _restoreFrame(JournalFrame frame) {
    final h = jsonDecode(frame.header) as _Json;
    if (h['format'] != 1) throw const FormatException('Unknown record version');
    _generation = h['generation'];
    final d = _habits(this)..serial = h['serial'];
    _versions = Map<String, int>.from(h['latest'] ?? {});
    adult = h['adult'];
    ageConfirmedAt = _date(h['confirmed'])?.toLocal();
    onboarded = h['onboarded'];
    stage = h['stage'];
    if (h['draft'] case final _Json draft) {
      d.template = draft['template'];
      d.plans = [for (final p in draft['plans']) _decodePlan(p)];
    }
    skin = h['skin'];
    concerns = Set<String>.from(h['concerns']);
    pregnant = h['pregnant'];
    haptics = h['haptics'];
    autoStart = h['autoStart'];
    motionMode = h['motion'];
    autoUpdates = h['autoUpdates'] != false;
    deferredUpdate = h['deferredUpdate'] is String ? h['deferredUpdate'] : null;
    updateDeferredAt = DateTime.tryParse(h['updateDeferredAt']?.toString() ?? '');
    _appearanceTheme = switch (h['appearanceTheme']) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    // Earlier builds wrote "system" even if Appearance had never been opened.
    // Keep explicit light/dark choices and remember a confirmed default too.
    _themeChosen =
        _appearanceTheme != ThemeMode.system ||
        (h['appearanceTheme'] == 'system' && h['themeChosen'] == true);
    weekStart = h['weekStart'];
    photoDay = h['photoDay'];
    photoMinute = h['photoMinute'];
    budget = h['budget'];
    quietStart = h['quietStart'];
    quietEnd = h['quietEnd'];
    quietHours = h['quiet'];
    followUp = h['followUp'];
    weekly = h['weekly'];
    photoReminder = h['photoReminder'];
    permission = h['permission'];
    pauseStart = _date(h['pauseStart']);
    pauseEnd = _date(h['pauseEnd']);
    pauseDismissed = _date(h['pauseDismissed']);
    revisions = {
      for (final e in (h['revisions'] as _Json).entries) DateTime.parse(e.key): e.value as int,
    };
    freezeAnchors = {
      for (final e in (h['anchors'] as _Json).entries)
        DateTime.parse(e.key): DateTime.parse(e.value),
    };
    prompted = _dateSet(h['prompted']);
    freezes = _dateSet(h['freezes']);
    declined = _dateSet(h['declined']);
    plans = [for (final id in h['active']) _decodePlan(jsonDecode(frame.plans[id]!))];
    history = {
      for (final day in frame.days.entries)
        DateTime.parse(day.key): [
          for (final o in jsonDecode(day.value)) _restoreOccurrence(o, DateTime.parse(day.key)),
        ],
    };
    checks = {
      for (final e in frame.checks.entries)
        DateTime.parse(e.key): _restoreCheck(jsonDecode(e.value)),
    };
    products = [
      for (final id in h['productOrder']) _restoreProduct(jsonDecode(frame.products[id]!)),
    ];
    if (onboarded && !adult ||
        plans.length != frame.plans.length ||
        products.length != frame.products.length ||
        weekStart < 1 ||
        weekStart > 7) {
      throw const FormatException('Journal verification failed');
    }
  }

  Future<void> attach(JournalStore store, {String zone = 'local'}) async {
    final frame = await store.load();
    if (frame != null) _restoreFrame(frame);
    currentZone = zone;
    _saved = frame;
    _store = store;
    tick();
    if (!await committed()) throw StateError('Journal cannot be written');
  }

  void _enqueue() {
    if (_store == null || savingFailed || _disposed) return;
    if (_pending != null) {
      _dirty = true;
      return;
    }
    final next = capture();
    if (next.sameAs(_saved)) return;
    _pending = _flush(next);
  }

  Future<bool> _flush(JournalFrame next) async {
    final db = _store!;
    try {
      while (true) {
        final fenced = await Reminders.prepare(this);
        int revision;
        try {
          revision = await db.commit(next);
        } catch (_) {
          if (fenced) await Reminders.abort(this);
          rethrow;
        }
        _saved = next;
        if (_dirty && capture().sameAs(_saved)) _dirty = false;
        if (!_dirty && Reminders.attachedTo(this)) {
          try {
            if (await Reminders.sync(this)) await db.acknowledge(revision);
          } catch (_) {
            // Keep the durable outbox pending. Startup and resume reconcile it.
          }
        }
        if (!_dirty) break;
        _dirty = false;
        next = capture();
        if (next.sameAs(_saved)) break;
      }
      return true;
    } catch (_) {
      savingFailed = true;
      if (!_disposed) _publish();
      return false;
    } finally {
      _pending = null;
    }
  }

  Future<bool> committed() => _pending ?? Future.value(!savingFailed);
  void retrySave() {
    if (!savingFailed) return;
    savingFailed = false;
    _dirty = false;
    refresh();
  }
}
