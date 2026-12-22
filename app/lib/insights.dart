part of 'main.dart';

/// All comparisons here use local civil dates, including the week that owned
/// a freeze when it was granted. A settings change cannot free that allowance.
extension LogInsights on Log {
  ({int current, int best}) streakSummary(DateTime through) {
    final cutoff = through.isAfter(today) ? today : through;
    var current = 0, best = 0;
    final dates = history.keys.where((d) => !d.isAfter(cutoff)).toList()..sort();
    for (final date in dates) {
      final result = dayResult(date);
      if (result == 1) {
        current++;
        best = math.max(best, current);
      } else if (result == 0 && date != today && !freezes.contains(date)) {
        current = 0;
      }
    }
    return (current: current, best: best);
  }

  bool freezeUsedFor(DateTime day) {
    final currentWeek = weekOf(day, weekStart);
    for (final date in freezes) {
      if (weekOf(date, weekStart) == currentWeek) return true;
      final grantedWeek = freezeAnchors[date];
      if (grantedWeek != null &&
          !day.isBefore(grantedWeek) &&
          day.isBefore(dayOffset(grantedWeek, 7)))
        return true;
    }
    return false;
  }

  bool get canOfferFreeze {
    final candidate = yesterday;
    return !declined.contains(candidate) &&
        !freezeUsedFor(candidate) &&
        dayResult(candidate) == 0 &&
        history[candidate]!.where((o) => !o.manual).every((o) => o.closed) &&
        streakAt(dayOffset(candidate, -1)) > 0;
  }

  Future<bool> commitFreeze(DateTime date, {required bool accept}) async {
    if (date != yesterday || !canOfferFreeze) return false;
    return save(() {
          if (accept) {
            freezes.add(date);
            freezeAnchors[date] = weekOf(date, weekStart);
          } else {
            declined.add(date);
          }
        }) &&
        await committed();
  }

  /// Append order is the tie breaker for events on the same civil day.
  List<ProductEvent> get productTimeline {
    final rows = products.indexed.toList()
      ..sort((a, b) {
        final date = b.$2.date.compareTo(a.$2.date);
        return date != 0 ? date : b.$1.compareTo(a.$1);
      });
    return [for (final row in rows) row.$2];
  }

  ProductEvent? mostRecentStart(DateTime day) {
    final earliest = dayOffset(day, -14);
    ProductEvent? latest;
    for (final e in products) {
      if (e.kind == ProductKind.started &&
          !e.date.isAfter(day) &&
          !e.date.isBefore(earliest) &&
          (latest == null || !e.date.isBefore(latest.date))) {
        latest = e;
      }
    }
    return latest;
  }

  Future<bool> recordProduct(ProductEvent event) async {
    if (event.id.isEmpty ||
        event.date != dateOnly(event.date) ||
        event.date.isAfter(today) ||
        event.name.trim().isEmpty ||
        event.name != event.name.trim() ||
        event.reminderDay != null ||
        event.reminderMinute != null ||
        (event.kind == ProductKind.replaced
            ? event.replacement.trim().isEmpty ||
                  event.replacement != event.replacement.trim() ||
                  sameProduct(event.name, event.replacement)
            : event.replacement.isNotEmpty))
      return false;
    final already = products.where((e) => e.id == event.id).firstOrNull;
    if (already != null) {
      // A delayed commit may already have succeeded, but an updated draft
      // cannot overwrite that event or schedule a second reminder.
      return already.date == event.date &&
          already.kind == event.kind &&
          already.name == event.name &&
          already.replacement == event.replacement &&
          already.note == event.note &&
          await committed();
    }
    return save(() => products.add(event)) && await committed();
  }

  Future<bool> undoProduct(String id) async {
    final index = products.indexWhere((e) => e.id == id);
    if (index < 0) return false;
    // A patch request is owned by its event, so removing the event also
    // removes its schedule projection from the next outbox write.
    return save(() => products.removeAt(index)) && await committed();
  }

  PatchAdmission admitPatch(String id, DateTime day, int minute) {
    final event = products.where((e) => e.id == id).firstOrNull;
    if (event == null ||
        event.kind != ProductKind.started ||
        event.reminderDay != null ||
        day != dayOffset(today, 1) ||
        minute < 0 ||
        minute >= 1440)
      return PatchAdmission.invalid;
    if (permission != 'exact' && permission != 'approximate') return PatchAdmission.denied;
    if (budget <= 0) return PatchAdmission.disabled;
    if (products.where((e) => e.reminderDay == day).length >= budget) {
      return PatchAdmission.full;
    }
    final quiet = quietStart < quietEnd
        ? minute >= quietStart && minute < quietEnd
        : minute >= quietStart || minute < quietEnd;
    return quietHours && quiet ? PatchAdmission.quiet : PatchAdmission.allowed;
  }

  Future<PatchAdmission> requestPatch(String id, DateTime day, int minute) async {
    final decision = admitPatch(id, day, minute);
    if (decision != PatchAdmission.allowed) return decision;
    final i = products.indexWhere((e) => e.id == id);
    if (!save(() => products[i] = products[i].withReminder(day, minute)) || !await committed())
      return PatchAdmission.invalid;
    return PatchAdmission.allowed;
  }
}

enum PatchAdmission { allowed, denied, disabled, full, quiet, invalid }

bool sameProduct(String left, String right) {
  String canonical(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  return canonical(left) == canonical(right);
}

String newProductKey() {
  final random = math.Random.secure();
  return List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// Shared composition for the pause preview and an explicitly started
/// barrier session. No new planned steps, alarm or streak credit are created.
Plan gentlePlan(Log g, AppLocalizations l) {
  final authored = g.plans.expand((p) => p.steps).where((s) => !s.strong);
  final defaults = [
    ('Cleanser', l.saf_gentle_cleanser, GlowGlyph.drop),
    ('Moisturizer', l.saf_gentle_moisturizer, GlowGlyph.jar),
    ('Sunscreen', l.saf_gentle_sunscreen, GlowGlyph.sun),
  ];
  CareStep step(String type, String title, GlowGlyph icon) {
    final source = authored.where((s) => s.type == type).firstOrNull;
    return (source?.copy() ?? CareStep(id: type, type: type, title: title, icon: icon))
      ..id = 'gentle-$type'
      ..outcome = Outcome.pending
      ..reason = ''
      ..days = null;
  }

  return Plan(
    id: 'pause-gentle',
    name: l.today_gentle,
    minute: g.minute,
    steps: [for (final row in defaults) step(row.$1, row.$2, row.$3)],
    remind: false,
    custom: true,
  );
}

Future<void> startGentleSession(BuildContext c) async {
  final g = c.readLog;
  if (!g.paused) return;
  final plan = gentlePlan(g, c.l);
  final existing = g.occurrences.where((o) => o.manual && o.plan.id == plan.id).firstOrNull;
  if (existing != null) {
    openSession(c, existing);
    return;
  }
  late Occurrence run;
  final date = g.today;
  final ok =
      g.save(() {
        run = g.snapshot(plan, date, manual: true)..started = true;
        (g.history[date] ??= []).add(run);
      }) &&
      await g.committed();
  if (!c.mounted) return;
  if (!ok) {
    toast(c, c.l.common_save_error);
  } else if (g.paused && g.today == date) {
    openSession(c, run);
  }
}

String _stepReason(AppLocalizations l, CareStep step) => switch (step.reason) {
  'pause' => l.rep_reason_pause,
  'Irritation' => l.today_irritated,
  'No time' => l.rep_reason_time,
  'Out of product' => l.rep_reason_out,
  'Other' => l.rep_reason_other,
  _ => step.outcome == Outcome.excused ? l.rep_not_counted : l.rep_reason_skip,
};

Future<void> showLogCalendar(BuildContext c, DateTime date) {
  vaultLock();
  return sheet<void>(c, (_) => _LogCalendar(date: dateOnly(date)));
}

/// Review only the snapshots that actually ran. Nothing here consults a
/// newer routine definition, reconstructs product names or requests media.
class _LogCalendar extends StatefulWidget {
  const _LogCalendar({required this.date});
  final DateTime date;
  @override
  State<_LogCalendar> createState() => _LogCalendarState();
}

class _LogCalendarState extends State<_LogCalendar> {
  late DateTime day = widget.date;
  final first = DateTime(1900);
  void select(DateTime next) {
    final today = context.readLog.today;
    if (next.isBefore(first)) return;
    setState(() => day = next.isAfter(today) ? today : dateOnly(next));
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log;
    final d = day.isAfter(g.today) ? g.today : day;
    final check = g.checks[d];
    final routines = g.history[d] ?? const <Occurrence>[];
    final events = g.products.reversed.where((e) => e.date == d);
    final date = DateFormat.yMMMMEEEEd(l.localeName).format(d);
    final status = [
      if (check?.rating != null) '${l.g_rating} · ${check!.rating}/5',
      if (check?.count != null) '${l.g_breakouts} · ${check!.count}',
      if (check?.irritated == true) l.rate_irritated_past(_pDay(c, d)),
      if (check?.note.isNotEmpty == true) check!.note,
    ];
    return GlowSheet(
      title: l.calendar_title,
      child: _pStack([
        LayoutBuilder(
          builder: (b, box) {
            final grid =
                box.maxWidth >= 7 * GlowSize.target &&
                MediaQuery.textScalerOf(b).scale(16) <= 20;
            return grid ? _month(c, g, d) : _dayPager(c, g, d);
          },
        ),
        const Divider(height: 1),
        Semantics(liveRegion: true, child: _pTitle(c, date, TypeRole.titleSmall)),
        if (g.freezes.contains(d))
          GlowBanner(kind: BannerKind.info, text: l.calendar_protected),
        GlowCard(
          kind: CardKind.hero,
          child: _pStack([
            _pTitle(c, l.rate_details, TypeRole.titleSmall),
            for (final line in status) Text(line, style: c.type[TypeRole.body]),
            _pButton(
              check == null ? l.calendar_checkin : l.calendar_edited,
              () => editCheckin(c, d),
              style: ButtonVariant.tonal,
            ),
          ], GlowSpace.s8),
        ),
        if (routines.isEmpty) _pNote(c, l.rep_activity_none),
        for (final run in routines) _occurrence(c, run),
        if (events.isNotEmpty) ...[
          const Divider(height: 1),
          _pTitle(c, l.prod_log, TypeRole.titleSmall),
          for (final event in events)
            ProductEventRow(
              event: ProductEventView(
                event.date,
                event.title(c),
                note: event.note.isEmpty ? null : event.note,
              ),
            ),
        ],
      ]),
      actions: const [],
    );
  }

  Widget _occurrence(BuildContext c, Occurrence run) {
    final l = c.l;
    String status(CareStep s) => switch (s.outcome) {
      Outcome.done => l.common_done,
      Outcome.skipped => '${l.today_skipped} · ${_stepReason(l, s)}',
      Outcome.excused => '${l.rep_not_counted} · ${_stepReason(l, s)}',
      Outcome.missed => l.today_missed,
      Outcome.pending => l.today_not_done,
      Outcome.active => l.today_in_progress,
    };
    return _pStack([
      const Divider(height: 1),
      _pTitle(c, run.plan.name, TypeRole.titleSmall),
      _pNote(
        c,
        run.manual
            ? l.calendar_extra
            : '${clockText(c, run.plan.minute)} · ${run.eligible == 0 ? l.rep_history_na : l.today_review_detail(run.done, run.eligible)}',
      ),
      for (final step in run.steps)
        GlowRow(
          leading: step.icon,
          title: step.title,
          detail: [if (step.product.isNotEmpty) step.product, status(step)].join('\n'),
        ),
    ], GlowSpace.s8);
  }

  Widget _dayPager(BuildContext c, Log g, DateTime d) {
    final before = dayOffset(d, -1), after = dayOffset(d, 1);
    final fmt = DateFormat.yMMMd(c.l.localeName);
    return Row(
      children: [
        IconButton(
          tooltip: fmt.format(before),
          onPressed: d.isAfter(first) ? () => select(before) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: PickerRow<DateTime>(
            kind: PickerKind.date,
            label: c.l.calendar_jump,
            value: d,
            firstDate: first,
            lastDate: g.today,
            display: fmt.format(d),
            onPicked: select,
          ),
        ),
        IconButton(
          tooltip: fmt.format(after),
          onPressed: d.isBefore(g.today) ? () => select(after) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  Widget _month(BuildContext c, Log g, DateTime d) {
    final l = c.l;
    final start = DateTime(d.year, d.month);
    final next = DateTime(d.year, d.month + 1);
    final prev = DateTime(d.year, d.month - 1);
    final lead = (start.weekday - g.weekStart) % 7;
    final count = dayOffset(next, -1).day;
    final month = DateFormat.yMMMM(l.localeName);
    final weekday = DateFormat.E(l.localeName);
    return _pStack([
      Row(
        children: [
          IconButton(
            tooltip: month.format(prev),
            onPressed: prev.isBefore(first) ? null : () => select(prev),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: PickerRow<DateTime>(
              kind: PickerKind.date,
              label: month.format(start),
              value: d,
              firstDate: first,
              lastDate: g.today,
              display: l.calendar_jump,
              onPicked: select,
            ),
          ),
          IconButton(
            tooltip: month.format(next),
            onPressed: next.isAfter(g.today) ? null : () => select(next),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      ExcludeSemantics(
        child: Row(
          children: [
            for (int i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    weekday.format(dayOffset(start, i - lead)),
                    style: c.type[TypeRole.label].copyWith(color: c.ink.text2),
                  ),
                ),
              ),
          ],
        ),
      ),
      for (int i = -lead; i < count; i += 7)
        Row(
          children: [
            for (int j = i; j < i + 7; j++)
              Expanded(
                child: j < 0 || j >= count
                    ? const SizedBox.shrink()
                    : _dayCell(c, g, dayOffset(start, j), d),
              ),
          ],
        ),
      _pNote(c, l.calendar_key),
    ], GlowSpace.s4);
  }

  Widget _dayCell(BuildContext c, Log g, DateTime d, DateTime selected) {
    final l = c.l;
    final picked = d == selected;
    final future = d.isAfter(g.today);
    final frozen = g.freezes.contains(d);
    final result = future ? null : g.dayResult(d);
    final icon = frozen
        ? Icons.ac_unit_rounded
        : result == null
        ? null
        : result == 1
        ? Icons.check_rounded
        : Icons.remove_rounded;
    final label = [
      DateFormat.yMMMMEEEEd(l.localeName).format(d),
      if (future)
        l.rep_future
      else if (frozen)
        l.calendar_frozen
      else if (result == 1)
        l.common_done
      else if (result == 0)
        l.today_not_done
      else if ((g.history[d] ?? []).any((o) => !o.manual))
        l.rep_not_counted
      else
        l.rep_unscheduled,
      if (!future && g.checks.containsKey(d)) l.calendar_recorded,
    ].join(', ');
    return Semantics(
      button: true,
      enabled: !future,
      selected: picked,
      label: label,
      child: Material(
        color: picked ? c.ink.accentContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(GlowRadius.m),
        child: InkWell(
          borderRadius: BorderRadius.circular(GlowRadius.m),
          onTap: future ? null : () => select(d),
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: GlowSize.target),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat.d(l.localeName).format(d),
                    style: c.type
                        .tabular(TypeRole.body)
                        .copyWith(
                          color: picked
                              ? c.ink.onAccentContainer
                              : future
                              ? c.ink.text3
                              : c.ink.text,
                          fontWeight: picked ? FontWeight.bold : null,
                        ),
                  ),
                  if (icon != null)
                    Icon(icon, size: 16, color: c.ink.accent)
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
